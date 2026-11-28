module Events
  module Activities
    class ActivityCreatedEvent < Event
      include ActivityEventConstants

      def self.event_type
        ACTIVITY_CREATED
      end

      def self.action
        CREATED_ACTION
      end

      def self.data_class
        Events::EventData::ActivityCreatedData
      end
    end
  end
end
