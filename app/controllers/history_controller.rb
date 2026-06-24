class HistoryController < ApplicationController
  def index
    sessions = WorkoutSession.recent.includes(:workout_template)
    # Group by the Monday of each session's week.
    @weeks = sessions.group_by { |s| (s.performed_on || s.created_at.to_date).beginning_of_week }
                     .sort_by { |week, _| week }
                     .reverse
  end
end
