class CreateExerciseTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :exercise_templates do |t|
      t.references :workout_template, null: false, foreign_key: true, index: false
      t.string :name
      t.integer :position
      t.integer :target_sets
      t.integer :rep_min
      t.integer :rep_max
      t.boolean :is_optional, default: false
      t.boolean :is_minimum, default: false
      t.text :notes

      t.timestamps
    end
    add_index :exercise_templates, [ :workout_template_id, :position ]
  end
end
