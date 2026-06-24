require "application_system_test_case"

class WorkoutsTest < ApplicationSystemTestCase
  setup do
    @push = WorkoutTemplate.create!(name: "Push", position: 1)
    @push.exercise_templates.create!(
      name: "Incline Dumbbell Press", position: 1, target_sets: 2,
      rep_min: 6, rep_max: 10, is_minimum: true
    )
    WorkoutTemplate.create!(name: "Pull", position: 2)
    WorkoutTemplate.create!(name: "Legs", position: 3)
  end

  test "starting a workout creates a session with set rows" do
    visit root_path
    assert_selector ".hero"
    click_on "Start Push"

    assert_text "Incline Dumbbell Press"
    assert_text "2 × 6–10 reps"
    assert_selector "form.set-row__form", count: 2
  end

  test "logging a set entry persists the values" do
    session = WorkoutSession.start_from(@push)
    visit workout_session_path(session)

    within first("form.set-row__form") do
      fill_in "set_entry[weight]", with: "22.5"
      fill_in "set_entry[reps]", with: "10"
      # Ticking "completed" auto-submits the row (the same shortcut used in the gym).
      check "set_entry[completed]"
    end

    # The progression helper only renders after a completed set is saved, so
    # waiting for it confirms the round-trip finished before we read the DB.
    assert_text "Ready to add weight"

    set = session.exercise_sessions.first.set_entries.order(:set_number).first
    assert_equal 22.5, set.weight.to_f
    assert_equal 10, set.reps
    assert set.completed?
  end

  test "completing a workout returns to the dashboard" do
    session = WorkoutSession.start_from(@push)
    visit workout_session_path(session)

    click_on "Finish workout"

    assert_text "completed. Nice work."
    assert_equal "completed", session.reload.status
  end
end
