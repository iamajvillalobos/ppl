class ExerciseSession < ApplicationRecord
  belongs_to :workout_session
  belongs_to :exercise_template, optional: true
  has_many :set_entries, -> { order(:set_number) }, dependent: :delete_all

  scope :completed, -> { where(completed: true) }

  def rep_range
    return rep_min.to_s if rep_max.blank? || rep_min == rep_max

    "#{rep_min}–#{rep_max}"
  end

  def completed_set_entries
    set_entries.select { |s| s.completed? && s.reps.present? }
  end

  # The most recent completed previous workout where an exercise with the same
  # name was logged. Returns the ExerciseSession or nil.
  def previous_performance
    @previous_performance ||=
      ExerciseSession
        .joins(:workout_session)
        .where(name: name)
        .where(workout_sessions: { status: "completed" })
        .where.not(workout_session_id: workout_session_id)
        .where("workout_sessions.performed_on <= ?", workout_session.performed_on || Date.current)
        .order("workout_sessions.performed_on DESC, workout_sessions.id DESC")
        .reject { |es| es.completed_set_entries.empty? }
        .first
  end

  # "20kg × 8, 8, 7" for the most recent completed previous session, or nil.
  def previous_performance_summary
    prev = previous_performance
    return nil if prev.nil?

    sets = prev.completed_set_entries
    return nil if sets.empty?

    weight = sets.map(&:weight).compact.max
    reps = sets.map { |s| s.reps }.join(", ")
    weight_label = weight.present? ? "#{format_weight(weight)}kg × " : ""
    "#{weight_label}#{reps}"
  end

  # Progression suggestion. Only meaningful once at least one set is completed.
  # Without RIR, the rule is simple: clear the top of the rep range on every
  # completed set and it's time to add weight.
  def progression_hint
    completed = completed_set_entries
    return nil if completed.empty?

    if rep_max.present? && completed.all? { |s| s.reps.present? && s.reps >= rep_max }
      "Ready to add weight next time."
    else
      "Repeat this weight next time."
    end
  end

  private

  def format_weight(value)
    value == value.to_i ? value.to_i.to_s : value.to_s
  end
end
