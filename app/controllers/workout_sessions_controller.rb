class WorkoutSessionsController < ApplicationController
  before_action :set_workout_session, only: [ :show, :update, :destroy, :complete ]

  def index
    redirect_to history_path
  end

  def show
    @exercise_sessions = @workout_session.exercise_sessions.includes(:set_entries)
  end

  # Start a workout from a template, in either full or minimum mode.
  def create
    template = WorkoutTemplate.find(params[:workout_template_id])
    @workout_session = WorkoutSession.start_from(template)

    redirect_to @workout_session
  end

  def update
    if @workout_session.update(workout_session_params)
      redirect_to @workout_session, notice: "Workout updated."
    else
      @exercise_sessions = @workout_session.exercise_sessions.includes(:set_entries)
      render :show, status: :unprocessable_entity
    end
  end

  def complete
    @workout_session.complete!
    redirect_to root_path, notice: "#{@workout_session.title} completed. Nice work."
  end

  def destroy
    @workout_session.destroy
    redirect_to history_path, notice: "Workout deleted."
  end

  private

  def set_workout_session
    @workout_session = WorkoutSession.find(params[:id])
  end

  def workout_session_params
    params.require(:workout_session).permit(:notes, :performed_on)
  end
end
