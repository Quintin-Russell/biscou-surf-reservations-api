module Events
  module Activities
    class ActivityUpdatedEvent < Event
      include ActivityEventConstants

      def self.event_type
        ACTIVITY_UPDATED
      end

      def self.action
        UPDATED_ACTION
      end

      def self.data_class
        Events::EventData::ActivityUpdateData
      end
    end
  end
end
