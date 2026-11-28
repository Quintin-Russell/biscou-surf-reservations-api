module Events
  module Activities
    class ActivityDeletedEvent < Event
      include ActivityEventConstants

      def self.event_type
        ACTIVITY_DELETED
      end

      def self.action
        DELETED_ACTION
      end

      def self.data_class
        Events::EventData::ActivityDeletedData
      end
    end
  end
end
