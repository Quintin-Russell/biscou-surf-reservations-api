module Events
  module EventData
    class ActivityUpdateData < BaseEventData
      ## Attributes
      attribute :activity_id, :string
      attribute :previous_values
      attribute :current_values
      attribute :updator, :string

      ## Validations
      validate :activity_exists?
      validate :updator_exists?

      # previous_values may legitimately be {} (e.g. creating an availability has no prior state)
      validates :current_values, presence: true

      private

      def activity_exists?
        errors.add(:activity_id, "activity_id must be a valid activity") unless Activity.exists?(id: activity_id)
      end

      def updator_exists?
        errors.add(:updator, "updator must be a valid user") unless User.exists?(id: updator)
      end
    end
  end
end
