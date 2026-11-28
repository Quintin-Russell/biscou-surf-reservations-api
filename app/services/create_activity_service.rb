# frozen_string_literal: true

class CreateActivityService
  class << self
    def perform(params:, created_by:)
      Activity.transaction do
        activity = Activity.create!(params)

        event_data = Events::EventData::ActivityCreatedData.new(activity_id: activity.id, created_by: created_by)
        EventPublisher.publish(
          event_class: Events::Activities::ActivityCreatedEvent,
          event_data: event_data
        )
        activity
      end
    end
  end
end
