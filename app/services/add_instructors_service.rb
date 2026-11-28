# frozen_string_literal: true

class AddInstructorsService
  class << self
    def perform(activity_availability_id:, instructor_ids:, created_by:)
      ActivityInstructor.transaction do
        availability = ActivityAvailability.find(activity_availability_id)
        ids_before = availability.activity_instructors.pluck(:user_id)

        instructor_ids.each do |user_id|
          ActivityInstructor.create!(activity_availability_id:, user_id:)
        end

        ids_after = availability.activity_instructors.reload.pluck(:user_id)

        event_data = Events::EventData::ActivityUpdateData.new(
          activity_id: availability.activity_id,
          updator: created_by,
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
