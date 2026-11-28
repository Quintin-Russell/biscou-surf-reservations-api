# frozen_string_literal: true

class UpdateActivityService
  class << self
    def perform(activity_id:, params:, updator:)
      Activity.transaction do
        activity = Activity.find(activity_id)
        fields = params.keys.map(&:to_s)
        previous_values = activity.attributes.slice(*fields)
        activity.update!(params)

        event_data = Events::EventData::ActivityUpdateData.new(
          activity_id:,
          updator:,
          previous_values:,
          current_values: activity.attributes.slice(*fields)
        )
        EventPublisher.publish(
          event_class: Events::Activities::ActivityUpdatedEvent,
          event_data:
        )

        activity
      end
    end
  end
end
