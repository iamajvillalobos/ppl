# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_24_121229) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "exercise_sessions", force: :cascade do |t|
    t.boolean "completed", default: false
    t.datetime "created_at", null: false
    t.integer "exercise_template_id"
    t.boolean "is_minimum", default: false
    t.boolean "is_optional", default: false
    t.string "name"
    t.integer "position"
    t.integer "rep_max"
    t.integer "rep_min"
    t.integer "target_sets"
    t.datetime "updated_at", null: false
    t.integer "workout_session_id", null: false
    t.index ["exercise_template_id"], name: "index_exercise_sessions_on_exercise_template_id"
    t.index ["workout_session_id", "position"], name: "index_exercise_sessions_on_workout_session_id_and_position"
  end

  create_table "exercise_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_minimum", default: false
    t.boolean "is_optional", default: false
    t.string "name"
    t.text "notes"
    t.integer "position"
    t.integer "rep_max"
    t.integer "rep_min"
    t.integer "target_sets"
    t.datetime "updated_at", null: false
    t.integer "workout_template_id", null: false
    t.index ["workout_template_id", "position"], name: "index_exercise_templates_on_workout_template_id_and_position"
  end

  create_table "set_entries", force: :cascade do |t|
    t.boolean "completed", default: false
    t.datetime "created_at", null: false
    t.integer "exercise_session_id", null: false
    t.integer "reps"
    t.integer "set_number"
    t.datetime "updated_at", null: false
    t.decimal "weight", precision: 8, scale: 2
    t.index ["exercise_session_id", "set_number"], name: "index_set_entries_on_exercise_session_id_and_set_number"
  end

  create_table "workout_sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "notes"
    t.date "performed_on"
    t.string "status", default: "in_progress"
    t.datetime "updated_at", null: false
    t.integer "workout_template_id", null: false
    t.index ["performed_on"], name: "index_workout_sessions_on_performed_on"
    t.index ["status"], name: "index_workout_sessions_on_status"
    t.index ["workout_template_id"], name: "index_workout_sessions_on_workout_template_id"
  end

  create_table "workout_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.integer "position"
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_workout_templates_on_position"
  end

  add_foreign_key "exercise_sessions", "exercise_templates", on_delete: :nullify
  add_foreign_key "exercise_sessions", "workout_sessions", on_delete: :cascade
  add_foreign_key "exercise_templates", "workout_templates"
  add_foreign_key "set_entries", "exercise_sessions", on_delete: :cascade
  add_foreign_key "workout_sessions", "workout_templates"
end
