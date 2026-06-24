class ExerciseTemplate < ApplicationRecord
  belongs_to :workout_template
  has_many :exercise_sessions, dependent: :nullify

  validates :name, presence: true
  validates :target_sets, numericality: { greater_than: 0 }, allow_nil: true

  before_create :assign_position

  private

  def assign_position
    self.position ||= (workout_template.exercise_templates.maximum(:position) || 0) + 1
  end
end
