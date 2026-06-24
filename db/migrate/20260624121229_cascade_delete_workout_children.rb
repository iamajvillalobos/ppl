class CascadeDeleteWorkoutChildren < ActiveRecord::Migration[8.1]
  # Let Postgres cascade-delete a workout's children in a single statement
  # instead of Rails destroying each row individually (slow across regions).
  def up
    remove_foreign_key :exercise_sessions, :workout_sessions
    add_foreign_key :exercise_sessions, :workout_sessions, on_delete: :cascade

    remove_foreign_key :set_entries, :exercise_sessions
    add_foreign_key :set_entries, :exercise_sessions, on_delete: :cascade
  end

  def down
    remove_foreign_key :exercise_sessions, :workout_sessions
    add_foreign_key :exercise_sessions, :workout_sessions

    remove_foreign_key :set_entries, :exercise_sessions
    add_foreign_key :set_entries, :exercise_sessions
  end
end
