# frozen_string_literal: true
class ActivityAvailabilitySerializer
  def initialize(activity_availability)
    @activity_availability = activity_availability
  end

  def safe_json
    {
      id: @activity_availability.id,
      activity_id: @activity_availability.activity_id,
      start_date: @activity_availability.start_date,
      end_date: @activity_availability.end_date,
      cost: @activity_availability.cost
    }
  end
end
