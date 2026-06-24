# Workout Tracker

A simple, mobile-first workout tracker for a 3-day **Push / Pull / Legs** rotation,
built to run until the end of 2026. The whole point is **consistency**: open it on
your phone, start the next workout, log your sets, and see how the week is going.

There is **no login and no user accounts** — it is a private app for one person.
Protect it with HTTP basic auth at your reverse proxy (see *Deployment* below).

## How it works

- Workouts rotate **Push → Pull → Legs → Push …**
- The next suggested workout is based on the **last *completed* session**, not the
  calendar. Miss a day and the rotation still picks up where you left off.
- One tap starts the full workout — no modes to choose. On a low-energy day, just
  do what you can and finish; showing up is what counts.
- Logging is just **weight × reps** plus a done toggle, with one optional note for
  the whole workout. You get a **"Last: 20kg × 8, 8, 7"** helper and a simple
  **progression hint** ("Ready to add weight" vs "Repeat this weight").

## Tech

- Ruby on Rails 8.1, Ruby 4.0 (`.ruby-version`)
- PostgreSQL everywhere — a local Docker Postgres in dev/test, Supabase in production
- Hotwire (Turbo/Stimulus) + importmap — no build step
- Plain CSS in `app/assets/stylesheets/application.css`, system fonts, dark mode

## Local setup

```bash
bin/setup            # installs gems, prepares the DB, and starts the dev server
```

Or step by step:

```bash
bundle install
bin/rails db:prepare # creates the DB and runs migrations
bin/rails db:seed    # loads the default Push/Pull/Legs plan (idempotent)
bin/rails server
```

Then open http://localhost:3000 on your phone or browser.

## Database setup

The app uses **PostgreSQL** in every environment. Locally, dev and test connect to
a Postgres on `localhost:5432` (defaults: user `postgres`, password `postgres`).
The `pg` gem builds against Homebrew's keg-only `libpq`:

```bash
bundle config set --local build.pg "--with-opt-dir=$(brew --prefix libpq)"
```

If you don't already have a local Postgres, run one in Docker:

```bash
docker run -d --name postgres17 -p 5432:5432 \
  -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=postgres \
  -v postgres17_data:/var/lib/postgresql/data postgres:17
```

Then create and migrate the databases (`ppl_development`, `ppl_test`):

```bash
bin/rails db:prepare   # create + load schema + seed (safe to run repeatedly)
bin/rails db:migrate   # run pending migrations
```

Override connection details with the standard `PGHOST` / `PGPORT` / `PGUSER` /
`PGPASSWORD` env vars. Production reads `DATABASE_URL` instead (see *Deployment*).

## Seed the default workout plan

```bash
bin/rails db:seed
```

Seeds are **idempotent** — templates are matched by name and exercises by name
within their template, so running it multiple times will not create duplicates.
To tweak the plan, edit `db/seeds.rb` and re-run `bin/rails db:seed`.

## Running tests

```bash
bin/rails test            # model + integration tests
bin/rails test:system     # browser/system tests (requires Chrome)
bin/rails test test/models test/system   # everything
```

Model tests cover the next-workout rotation, building sessions from templates,
and the progression helper. System tests cover starting a workout, logging sets,
and completing a workout.

## Deploy to Render

The repo includes a `render.yaml` Blueprint that runs the app as a Docker web
service. The database is **not** managed by Render — it points at your Supabase
Postgres.

1. In Supabase, open **Connect** and copy the **Session pooler** connection string:
   `postgresql://postgres.[PROJECT-REF]:[PASSWORD]@aws-0-[REGION].pooler.supabase.com:5432/postgres`

   > **Use the Session pooler, not the Direct connection.** Render is IPv4-only,
   > but Supabase's free-tier direct connection (`db.[PROJECT].supabase.co:5432`) is
   > IPv6-only, so Render can't reach it. The session pooler is IPv4 and supports
   > prepared statements + advisory locks, so migrations work with no app changes.
   > Avoid the Transaction pooler (port `6543`) — it breaks migrations. Append
   > `?sslmode=require` if you hit SSL errors.

2. In Render: **New → Blueprint**, point it at this repo. It picks up `render.yaml`.
3. Set the two secret env vars in the Render dashboard (they're `sync: false`):
   - `RAILS_MASTER_KEY` — the contents of `config/master.key`
   - `DATABASE_URL` — the session pooler string from step 1
4. Deploy. On boot the container runs `db:prepare` (loads schema + migrations) and
   `db:seed` (loads the Push/Pull/Legs plan, idempotent), so there's nothing to run
   by hand — handy since the free tier has no shell.

Notes:
- `HTTP_PORT=10000` in `render.yaml` makes Thruster listen on the port Render routes
  to. Render terminates TLS at the edge; `config.assume_ssl` is enabled so cookies
  and generated URLs use https.
- Health checks hit `/up`.
- Free web services sleep after inactivity and cold-start on the next request.

## Deployment (cheap VPS)

The project ships with a `Dockerfile` and a Kamal config (`config/deploy.yml`).
Kamal deploys the app as a Docker container to any VPS over SSH.

1. Create a project on [Supabase](https://supabase.com) and copy its Postgres
   connection string from **Project Settings → Database**, e.g.
   `postgresql://postgres:[PASSWORD]@db.[PROJECT].supabase.co:5432/postgres`.
2. Edit `config/deploy.yml`: set your server IP under `servers.web`, your image
   `registry`, and (optionally) a `proxy.host` for SSL via Let's Encrypt.
3. Provide secrets to Kamal — `.kamal/secrets` reads `RAILS_MASTER_KEY` from
   `config/master.key` and `DATABASE_URL` from your shell. Export the Supabase
   string before deploying:

   ```bash
   export DATABASE_URL='postgresql://postgres:[PASSWORD]@db.[PROJECT].supabase.co:5432/postgres'
   ```

4. Deploy:

   ```bash
   bin/kamal setup     # first time
   bin/kamal deploy    # subsequent deploys
   ```

   On boot the container runs `bin/rails db:prepare`, which loads the schema and
   runs migrations against Supabase.

5. Seed the plan on the server once:

   ```bash
   bin/kamal app exec 'bin/rails db:seed'
   ```

> **Connection string note:** use the **direct** connection (port `5432`) so
> migrations and prepared statements work. If you use Supabase's transaction
> pooler (port `6543`) instead, append `?prepared_statements=false` to the URL.

### Persistent storage

The database lives on Supabase, so nothing DB-related needs a server volume.
The Kamal volume (`ppl_storage:/rails/storage` in `config/deploy.yml`) is only for
local Active Storage uploads — keep it if you use Active Storage, otherwise it's
harmless.

### Database backup

Supabase takes automatic daily backups on the free tier. For your own copy, use
`pg_dump` against the connection string:

```bash
pg_dump "$DATABASE_URL" --no-owner --format=custom --file="ppl-$(date +%F).dump"
```

Restore with `pg_restore --clean --no-owner -d "$DATABASE_URL" ppl-YYYY-MM-DD.dump`.

### ⚠️ Protect the app — there is no login

This app has **no authentication of any kind**. Anyone who can reach the URL can
see and edit your data. Put **HTTP basic auth at the reverse proxy level** (Caddy,
Nginx, Traefik, or Cloudflare Access) in front of it.

Example with Caddy:

```caddy
ppl.example.com {
    basic_auth {
        myuser <bcrypt-hash>   # generate with: caddy hash-password
    }
    reverse_proxy localhost:80
}
```

Example with Nginx:

```nginx
location / {
    auth_basic "Workout Tracker";
    auth_basic_user_file /etc/nginx/.htpasswd;   # create with: htpasswd -c
    proxy_pass http://127.0.0.1:80;
}
```
