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
- SQLite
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

The app uses SQLite. Database files live in `storage/`.

```bash
bin/rails db:prepare   # create + migrate (safe to run repeatedly)
bin/rails db:migrate   # run pending migrations
```

## Seed the default workout plan

```bash
bin/rails db:seed
```

Seeds are **idempotent** — templates are matched by name and exercises by name
within their template, so running it multiple times will not create duplicates.
You can also edit the plan in-app under **Settings**.

## Running tests

```bash
bin/rails test            # model + integration tests
bin/rails test:system     # browser/system tests (requires Chrome)
bin/rails test test/models test/system   # everything
```

Model tests cover the next-workout rotation, building sessions from templates,
and the progression helper. System tests cover starting a workout, logging sets,
and completing a workout.

## Deployment (cheap VPS)

The project ships with a `Dockerfile` and a Kamal config (`config/deploy.yml`).
Kamal deploys the app as a Docker container to any VPS over SSH.

1. Edit `config/deploy.yml`: set your server IP under `servers.web`, your image
   `registry`, and (optionally) a `proxy.host` for SSL via Let's Encrypt.
2. Put your `RAILS_MASTER_KEY` in `.kamal/secrets`.
3. Deploy:

   ```bash
   bin/kamal setup     # first time
   bin/kamal deploy    # subsequent deploys
   ```

4. Seed the plan on the server once:

   ```bash
   bin/kamal app exec 'bin/rails db:seed'
   ```

### SQLite persistent storage

SQLite database files are stored in `storage/`, which Kamal mounts as a persistent
Docker volume (`config/deploy.yml`):

```yaml
volumes:
  - "ppl_storage:/rails/storage"
```

This keeps your data across deploys and container restarts. Point this at a mounted
disk that is backed up off-server if you can.

### SQLite backup

Back up the production database with the SQLite online backup command (safe while
the app is running):

```bash
# On the server / inside the container, with the storage volume mounted:
sqlite3 storage/production.sqlite3 ".backup '/backups/ppl-$(date +%F).sqlite3'"
```

Copy the resulting file off the server (e.g. `scp`, `rclone`, or a cron job).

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
