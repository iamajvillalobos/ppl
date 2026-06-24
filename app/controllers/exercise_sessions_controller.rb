class ExerciseSessionsController < ApplicationController
  def update
    @exercise_session = ExerciseSession.find(params[:id])
    @exercise_session.update(exercise_session_params)
    redirect_to @exercise_session.workout_session, anchor: dom_anchor
  end

  private

  def exercise_session_params
    params.require(:exercise_session).permit(:completed)
  end

  def dom_anchor
    "exercise_#{@exercise_session.id}"
  end
end
