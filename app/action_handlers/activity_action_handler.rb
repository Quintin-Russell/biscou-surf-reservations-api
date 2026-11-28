# frozen_string_literal: true

class ActivityActionHandler
  def self.process_action(action)
    raise Exceptions::MissingEventParametersError("cannot process event without an action") unless action.present?

    case action
    when "created"
      handle_activity_created
    when "updated"
      handle_activity_updated
    when "deleted"
      handle_activity_deleted
    else
      raise Exceptions::UnbroadcastableEvent
    end
  end

  private

  def self.handle_activity_created
    puts "activity event created"
  end

  def self.handle_activity_updated
    puts "activity event updated"
  end

  def self.handle_activity_deleted
    puts "activity event deleted"
  end
end
