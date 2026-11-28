# frozen_string_literal: true

class DestroyActivityService
  class << self
    def perform(activity_id:, deleted_by:)
      Activity.transaction do
        activity = Activity.find(activity_id)
        activity.destroy!

        event_data = Events::EventData::ActivityDeletedData.new(activity_id:, deleted_by:)
        EventPublisher.publish(
          event_class: Events::Activities::ActivityDeletedEvent,
          event_data:
        )

        activity
      end
    end
  end
end
