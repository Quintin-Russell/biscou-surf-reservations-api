class ActivityInstructor < ApplicationRecord
  belongs_to :activity_availability
  belongs_to :user

  validates :user_id, uniqueness: { scope: :activity_availability_id }
  validate :user_has_employee_permission

  private

  def user_has_employee_permission
    return unless user

    unless UserPermissionsConstants::EMPLOYEE_PERMISSIONS.include?(user.permission)
      errors.add(:user, "must have an employee-eligible permission")
    end
  end
end
