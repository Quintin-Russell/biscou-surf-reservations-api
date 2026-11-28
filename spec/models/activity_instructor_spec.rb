require 'rails_helper'

RSpec.describe ActivityInstructor, type: :model do
  describe '#user_has_employee_permission' do
    let(:availability) { create(:activity_availability) }

    it 'is invalid when the user does not have an employee-eligible permission' do
      guest = create(:user, permission: UserPermissionsConstants::GUEST_PERMISSION)
      instructor = build(:activity_instructor, activity_availability: availability, user: guest)

      expect(instructor).not_to be_valid
      expect(instructor.errors[:user]).to include('must have an employee-eligible permission')
    end

    UserPermissionsConstants::EMPLOYEE_PERMISSIONS.each do |permission|
      it "is valid for a user with the #{permission} permission" do
        user = create(:user, permission: permission)
        instructor = build(:activity_instructor, activity_availability: availability, user: user)

        expect(instructor).to be_valid
      end
    end
  end
end
