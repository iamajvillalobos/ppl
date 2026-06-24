require "test_helper"

class ExerciseSessionTest < ActiveSupport::TestCase
  setup do
    @template = WorkoutTemplate.create!(name: "Push", position: 1)
    @exercise_template = @template.exercise_templates.create!(
      name: "Incline Dumbbell Press", position: 1, target_sets: 3, rep_min: 6, rep_max: 10
    )
  end

  def build_session(performed_on:, status: "completed")
    session = WorkoutSession.create!(
      workout_template: @template, performed_on: performed_on, status: status
    )
    session.exercise_sessions.create!(
      exercise_template: @exercise_template, position: 1, name: "Incline Dumbbell Press",
      target_sets: 3, rep_min: 6, rep_max: 10
    )
  end

  test "progression hint suggests adding weight when every completed set hits the top" do
    es = build_session(performed_on: Date.current, status: "in_progress")
    3.times { |i| es.set_entries.create!(set_number: i + 1, weight: 20, reps: 10, completed: true) }

    assert_equal "Ready to add weight next time.", es.progression_hint
  end

  test "progression hint suggests repeat when reps below top of range" do
    es = build_session(performed_on: Date.current, status: "in_progress")
    es.set_entries.create!(set_number: 1, weight: 20, reps: 8, completed: true)

    assert_equal "Repeat this weight next time.", es.progression_hint
  end

  test "no progression hint without any completed set" do
    es = build_session(performed_on: Date.current, status: "in_progress")
    es.set_entries.create!(set_number: 1, weight: 20, reps: 10, completed: false)

    assert_nil es.progression_hint
  end

  test "previous performance summary finds the most recent completed session" do
    older = build_session(performed_on: 7.days.ago)
    older.set_entries.create!(set_number: 1, weight: 18, reps: 8, completed: true)

    recent = build_session(performed_on: 2.days.ago)
    recent.set_entries.create!(set_number: 1, weight: 20, reps: 8, completed: true)
    recent.set_entries.create!(set_number: 2, weight: 20, reps: 7, completed: true)

    current = build_session(performed_on: Date.current, status: "in_progress")

    assert_equal "20kg × 8, 7", current.previous_performance_summary
  end

  test "previous performance summary is nil with no prior data" do
    current = build_session(performed_on: Date.current, status: "in_progress")
    assert_nil current.previous_performance_summary
  end
end
