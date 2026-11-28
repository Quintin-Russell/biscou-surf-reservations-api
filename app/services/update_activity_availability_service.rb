# frozen_string_literal: true

class UpdateActivityAvailabilityService
  class << self
    def perform(activity_availability_id:, params:, updator:)
      ActivityAvailability.transaction do
        availability = ActivityAvailability.find(activity_availability_id)
        fields = params.keys.map(&:to_s)
        previous_values = availability.attributes.slice(*fields)
        availability.update!(params)

        event_data = Events::EventData::ActivityUpdateData.new(
          activity_id: availability.activity_id,
          updator:,
          previous_values:,
          current_values: availability.attributes.slice(*fields)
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
