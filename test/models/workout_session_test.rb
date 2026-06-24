require "test_helper"

class WorkoutSessionTest < ActiveSupport::TestCase
  setup do
    @push = WorkoutTemplate.create!(name: "Push", position: 1)
    @incline = @push.exercise_templates.create!(
      name: "Incline Dumbbell Press", position: 1, target_sets: 3,
      rep_min: 6, rep_max: 10, is_minimum: true
    )
    @fly = @push.exercise_templates.create!(
      name: "Chest Fly", position: 2, target_sets: 2, rep_min: 12, rep_max: 15
    )
    @dips = @push.exercise_templates.create!(
      name: "Dips", position: 3, target_sets: 2, rep_min: 10, rep_max: 12, is_optional: true
    )
  end

  test "starting a workout copies every exercise and builds blank sets" do
    session = WorkoutSession.start_from(@push)

    assert_equal "in_progress", session.status
    assert_equal Date.current, session.performed_on
    assert_equal 3, session.exercise_sessions.count
    assert_equal [ "Incline Dumbbell Press", "Chest Fly", "Dips" ], session.exercise_sessions.order(:position).map(&:name)
    assert_equal [ 3, 2, 2 ], session.exercise_sessions.order(:position).map { |e| e.set_entries.count }
    assert session.exercise_sessions.all? { |e| e.set_entries.all? { |s| !s.completed? } }
  end

  test "core lifts are preserved on the exercise session" do
    session = WorkoutSession.start_from(@push)
    incline = session.exercise_sessions.find_by(name: "Incline Dumbbell Press")
    assert incline.is_minimum?, "core lift flag should carry over from the template"
  end

  test "complete! marks the session completed" do
    session = WorkoutSession.start_from(@push)
    session.complete!

    assert session.completed?
    assert_equal "completed", session.reload.status
  end

  test "destroying a session removes all its exercises and sets" do
    session = WorkoutSession.start_from(@push)
    exercise_ids = session.exercise_sessions.pluck(:id)
    set_ids = SetEntry.where(exercise_session_id: exercise_ids).pluck(:id)

    assert_equal 3, exercise_ids.size
    assert_equal 7, set_ids.size

    session.destroy

    assert_not WorkoutSession.exists?(session.id)
    assert_equal 0, ExerciseSession.where(id: exercise_ids).count, "exercise sessions should be gone"
    assert_equal 0, SetEntry.where(id: set_ids).count, "set entries should cascade-delete"
  end

  test "deleting a session leaves no orphaned set entries via the database cascade" do
    session = WorkoutSession.start_from(@push)
    exercise = session.exercise_sessions.first

    # Delete the session row directly (no Rails callbacks) to prove the DB
    # foreign key cascades to exercise_sessions and set_entries.
    WorkoutSession.where(id: session.id).delete_all

    assert_equal 0, ExerciseSession.where(workout_session_id: session.id).count
    assert_equal 0, SetEntry.where(exercise_session_id: exercise.id).count
  end
end
