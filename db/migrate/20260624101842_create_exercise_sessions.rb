class CreateExerciseSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :exercise_sessions do |t|
      t.references :workout_session, null: false, foreign_key: true, index: false
      t.references :exercise_template, null: true, foreign_key: { on_delete: :nullify }
      t.integer :position
      t.string :name
      t.integer :target_sets
      t.integer :rep_min
      t.integer :rep_max
      t.boolean :is_optional, default: false
      t.boolean :is_minimum, default: false
      t.boolean :completed, default: false
      t.text :notes

      t.timestamps
    end
    add_index :exercise_sessions, [ :workout_session_id, :position ]
  end
end
