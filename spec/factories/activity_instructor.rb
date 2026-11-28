FactoryBot.define do
  factory :activity_instructor do
    activity_availability
    user { association :user, permission: UserPermissionsConstants::EMPLOYEE_PERMISSION }
  end
end
