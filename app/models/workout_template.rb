class WorkoutTemplate < ApplicationRecord
  has_many :exercise_templates, -> { order(:position) }, dependent: :destroy
  has_many :workout_sessions, dependent: :destroy

  validates :name, presence: true

  default_scope { order(:position) }

  # The next workout never depends on the calendar — it is always the template
  # that follows the last *completed* session in the rotation.
  def self.next_after_last_completed
    last_completed = WorkoutSession.completed.order(:performed_on, :id).last

    if last_completed.nil?
      first
    else
      after(last_completed.workout_template)
    end
  end

  # Returns the template that comes after the given one in the rotation,
  # wrapping back to the first when we reach the end.
  def self.after(template)
    list = all.to_a
    return first if template.nil? || list.empty?

    index = list.index { |t| t.id == template.id }
    return first if index.nil?

    list[(index + 1) % list.size]
  end
end
