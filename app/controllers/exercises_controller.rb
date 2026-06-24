class ExercisesController < ApplicationController
  def index
    @names = ExerciseSession.distinct.order(:name).pluck(:name)
  end

  def show
    @name = params[:name]
    @sessions = ExerciseSession
      .joins(:workout_session)
      .where(name: @name)
      .includes(:set_entries, :workout_session)
      .order("workout_sessions.performed_on DESC, workout_sessions.id DESC")

    redirect_to exercises_path, alert: "No history for that exercise." if @sessions.empty?
  end
end
