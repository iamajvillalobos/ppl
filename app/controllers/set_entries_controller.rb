class SetEntriesController < ApplicationController
  before_action :set_set_entry, only: [ :update, :destroy ]

  def create
    @exercise_session = ExerciseSession.find(params[:exercise_session_id])
    @exercise_session.set_entries.create!
    redirect_to @exercise_session.workout_session, anchor: "exercise_#{@exercise_session.id}"
  end

  def update
    @set_entry.update(set_entry_params)
    redirect_to @set_entry.exercise_session.workout_session,
      anchor: "exercise_#{@set_entry.exercise_session_id}"
  end

  def destroy
    exercise_session = @set_entry.exercise_session
    @set_entry.destroy
    redirect_to exercise_session.workout_session, anchor: "exercise_#{exercise_session.id}"
  end

  private

  def set_set_entry
    @set_entry = SetEntry.find(params[:id])
  end

  def set_entry_params
    params.require(:set_entry).permit(:weight, :reps, :completed)
  end
end
