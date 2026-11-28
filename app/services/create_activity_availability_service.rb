# frozen_string_literal: true

class CreateActivityAvailabilityService
  class << self
    def perform(activity_id:, start_date:, end_date:, cost:, created_by:)
      ActivityAvailability.transaction do
        availability = ActivityAvailability.create!(activity_id:, start_date:, end_date:, cost:)

        event_data = Events::EventData::ActivityUpdateData.new(
          activity_id:,
          updator: created_by,
          previous_values: {},
          current_values: {
            availability_id: availability.id,
            start_date: availability.start_date,
            end_date: availability.end_date,
            cost: availability.cost
          }
        )
        EventPublisher.publish(
          event_class: Events::Activities::ActivityUpdatedEvent,
          event_data:
        )

        availability
      end
    end
  end
end
