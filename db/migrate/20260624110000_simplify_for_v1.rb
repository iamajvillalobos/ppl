class SimplifyForV1 < ActiveRecord::Migration[8.1]
  def change
    # v1 keeps logging to the essentials: weight × reps and a single workout note.
    remove_column :set_entries, :rir, :integer
    remove_column :set_entries, :notes, :text
    remove_column :exercise_sessions, :notes, :text

    # One workout flow only — the minimum/full mode toggle is gone.
    remove_column :workout_sessions, :mode, :string, default: "full"
  end
end
