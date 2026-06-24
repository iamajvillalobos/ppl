class DashboardController < ApplicationController
  def index
    @suggested_template = WorkoutTemplate.next_after_last_completed
    @templates = WorkoutTemplate.all

    completed = WorkoutSession.completed
    @total_completed = completed.count
    @last_completed = completed.recent.first

    @this_week_count = completed.where(performed_on: Date.current.all_week).count

    month = Date.current.all_month
    completed_this_month = completed.where(performed_on: month).count
    # A simple completion rate: completed workouts vs. the ~3-per-week target so far.
    target_so_far = expected_workouts_for_month(month)
    @month_rate = target_so_far.zero? ? 0 : ((completed_this_month.to_f / target_so_far) * 100).round
    @month_completed = completed_this_month

    @recent_sessions = WorkoutSession.recent.limit(8).includes(:workout_template)
  end

  private

  # The plan targets 3 workouts per week. Count whole weeks elapsed in the month
  # up to today (capped at the month end) and multiply by 3.
  def expected_workouts_for_month(month_range)
    start = month_range.begin
    finish = [ Date.current, month_range.end ].min
    days = (finish - start).to_i + 1
    weeks = days / 7.0
    (weeks * 3).round
  end
end
