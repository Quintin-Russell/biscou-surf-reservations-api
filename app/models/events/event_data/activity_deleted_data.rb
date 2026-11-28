module Events
  module EventData
    class ActivityDeletedData < BaseEventData
      ## Attributes
      attribute :activity_id, :string
      attribute :deleted_by, :string

      ## Validations
      validate :deleted_by_exists
      validates :activity_id, presence: true

      private

      def deleted_by_exists
        errors.add(:deleted_by, "doesn't exist") unless deleted_by.present? && User.exists?(id: deleted_by)
      end
    end
  end
end
