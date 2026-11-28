class Activity < ApplicationRecord
  has_many :activity_availabilities, dependent: :destroy

  attribute :name, type: String
  attribute :description, type: String
  attribute :base_cost, type: :decimal
  attribute :duration, type: :decimal

  validates :name, :description, :base_cost, :duration, presence: true
  validates :base_cost, :duration, numericality: { greater_than_or_equal_to: 0 }
end
