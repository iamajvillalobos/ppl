class WorkoutSession < ApplicationRecord
  belongs_to :workout_template
  # delete_all + Postgres ON DELETE CASCADE removes children in one statement
  # rather than instantiating and destroying each row (costly across regions).
  has_many :exercise_sessions, -> { order(:position) }, dependent: :delete_all

  STATUSES = %w[in_progress completed].freeze

  validates :status, inclusion: { in: STATUSES }

  scope :completed, -> { where(status: "completed") }
  scope :in_progress, -> { where(status: "in_progress") }
  scope :recent, -> { order(performed_on: :desc, created_at: :desc) }

  # Build a workout session from a template, copying every exercise and
  # generating blank set entries based on each exercise's target sets.
  def self.start_from(template)
    session = nil
    transaction do
      session = create!(
        workout_template: template,
        performed_on: Date.current,
        status: "in_progress"
      )

      template.exercise_templates.order(:position).each_with_index do |et, index|
        exercise = session.exercise_sessions.create!(
          exercise_template: et,
          position: index + 1,
          name: et.name,
          target_sets: et.target_sets,
          rep_min: et.rep_min,
          rep_max: et.rep_max,
          is_optional: et.is_optional,
          is_minimum: et.is_minimum
        )

        (et.target_sets || 1).times do |i|
          exercise.set_entries.create!(set_number: i + 1)
        end
      end
    end

    session
  end

  def completed?
    status == "completed"
  end

  def complete!
    update!(status: "completed", performed_on: performed_on || Date.current)
  end

  def title
    workout_template.name
  end
end
