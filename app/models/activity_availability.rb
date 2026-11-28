class ActivityAvailability < ApplicationRecord
  belongs_to :activity
  has_many :activity_instructors, dependent: :destroy
  has_many :instructors, through: :activity_instructors, source: :user

  attribute :start_date, type: Date
  attribute :end_date, type: Date
  attribute :cost, type: :decimal

  validates :start_date, :end_date, :cost, presence: true
  validates :cost, numericality: { greater_than_or_equal_to: 0 }
  validate :end_after_start
  validate :no_overlapping_availability

  private

  def end_after_start
    return unless start_date && end_date
    errors.add(:end_date, "must be after start date") unless end_date > start_date
  end

  def no_overlapping_availability
    return unless activity_id && start_date && end_date

    siblings = activity.activity_availabilities.where.not(id: id)
    overlaps = siblings.where("start_date <= ? AND end_date >= ?", end_date, start_date)
    errors.add(:base, "overlaps an existing availability for this activity") if overlaps.exists?
  end
end
