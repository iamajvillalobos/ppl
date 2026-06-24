class CreateWorkoutSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :workout_sessions do |t|
      t.references :workout_template, null: false, foreign_key: true
      t.date :performed_on
      t.string :status, default: "in_progress"
      t.string :mode, default: "full"
      t.text :notes

      t.timestamps
    end
    add_index :workout_sessions, :performed_on
    add_index :workout_sessions, :status
  end
end
