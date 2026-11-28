# frozen_string_literal: true
class ActivityInstructorSerializer
  def initialize(activity_instructor)
    @activity_instructor = activity_instructor
  end

  def safe_json
    {
      id: @activity_instructor.id,
      activity_availability_id: @activity_instructor.activity_availability_id,
      user_id: @activity_instructor.user_id
    }
  end
end
