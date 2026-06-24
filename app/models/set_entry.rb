class SetEntry < ApplicationRecord
  belongs_to :exercise_session

  scope :completed, -> { where(completed: true) }

  before_create :assign_set_number

  def display_weight
    return nil if weight.blank?

    weight == weight.to_i ? weight.to_i.to_s : weight.to_s
  end

  private

  def assign_set_number
    self.set_number ||= (exercise_session.set_entries.maximum(:set_number) || 0) + 1
  end
end
