# frozen_string_literal: true

class RemoveInstructorsService
  class << self
    def perform(activity_availability_id:, instructor_ids:, updator:)
      ActivityInstructor.transaction do
        availability = ActivityAvailability.find(activity_availability_id)
        ids_before = availability.activity_instructors.pluck(:user_id)

        availability.activity_instructors.where(user_id: instructor_ids).destroy_all

        ids_after = availability.activity_instructors.reload.pluck(:user_id)

        event_data = Events::EventData::ActivityUpdateData.new(
          activity_id: availability.activity_id,
          updator:,
          previous_values: { instructor_ids: ids_before },
          current_values: { instructor_ids: ids_after }
        )
        EventPublisher.publish(
          event_class: Events::Activities::ActivityUpdatedEvent,
          event_data:
        )

        availability.activity_instructors.reload
      end
    end
  end
end
