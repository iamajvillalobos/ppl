class CreateWorkoutTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :workout_templates do |t|
      t.string :name
      t.integer :position
      t.text :description

      t.timestamps
    end
    add_index :workout_templates, :position
  end
end
