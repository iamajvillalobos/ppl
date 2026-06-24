require "test_helper"

class WorkoutTemplateTest < ActiveSupport::TestCase
  setup do
    @push = WorkoutTemplate.create!(name: "Push", position: 1)
    @pull = WorkoutTemplate.create!(name: "Pull", position: 2)
    @legs = WorkoutTemplate.create!(name: "Legs", position: 3)
  end

  test "suggests the first template when nothing is completed" do
    assert_equal @push, WorkoutTemplate.next_after_last_completed
  end

  test "suggests Pull after the last completed workout was Push" do
    WorkoutSession.create!(workout_template: @push, performed_on: Date.current, status: "completed")
    assert_equal @pull, WorkoutTemplate.next_after_last_completed
  end

  test "suggests Legs after Pull" do
    WorkoutSession.create!(workout_template: @pull, performed_on: Date.current, status: "completed")
    assert_equal @legs, WorkoutTemplate.next_after_last_completed
  end

  test "wraps back to Push after Legs" do
    WorkoutSession.create!(workout_template: @legs, performed_on: Date.current, status: "completed")
    assert_equal @push, WorkoutTemplate.next_after_last_completed
  end

  test "ignores in-progress sessions and uses the last completed one" do
    WorkoutSession.create!(workout_template: @push, performed_on: 2.days.ago, status: "completed")
    # A newer, still in-progress Legs session should not change the suggestion.
    WorkoutSession.create!(workout_template: @legs, performed_on: Date.current, status: "in_progress")
    assert_equal @pull, WorkoutTemplate.next_after_last_completed
  end
end
