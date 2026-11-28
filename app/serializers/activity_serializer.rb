# frozen_string_literal: true
class ActivitySerializer
  def initialize(activity)
    @activity = activity
  end

  def safe_json
    {
      id: @activity.id,
      name: @activity.name,
      description: @activity.description,
      base_cost: @activity.base_cost,
      duration: @activity.duration
    }
  end
end
