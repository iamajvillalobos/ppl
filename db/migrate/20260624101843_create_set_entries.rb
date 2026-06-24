class CreateSetEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :set_entries do |t|
      t.references :exercise_session, null: false, foreign_key: true, index: false
      t.integer :set_number
      t.decimal :weight, precision: 8, scale: 2
      t.integer :reps
      t.integer :rir
      t.boolean :completed, default: false
      t.text :notes

      t.timestamps
    end
    add_index :set_entries, [ :exercise_session_id, :set_number ]
  end
end
