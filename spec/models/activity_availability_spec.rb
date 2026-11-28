require 'rails_helper'

RSpec.describe ActivityAvailability, type: :model do
  describe '#no_overlapping_availability' do
    let(:activity) { create(:activity) }

    it 'is invalid when the date range overlaps an existing availability on the same activity' do
      create(:activity_availability, activity: activity, start_date: Date.today + 1.week, end_date: Date.today + 3.weeks)
      overlapping = build(:activity_availability, activity: activity, start_date: Date.today + 2.weeks, end_date: Date.today + 4.weeks)

      expect(overlapping).not_to be_valid
      expect(overlapping.errors[:base]).to include('overlaps an existing availability for this activity')
    end

    it 'is valid when the date range does not overlap' do
      create(:activity_availability, activity: activity, start_date: Date.today + 1.week, end_date: Date.today + 2.weeks)
      non_overlapping = build(:activity_availability, activity: activity, start_date: Date.today + 3.weeks, end_date: Date.today + 4.weeks)

      expect(non_overlapping).to be_valid
    end

    it 'is valid when the overlap is with an availability on a different activity' do
      other_activity = create(:activity)
      create(:activity_availability, activity: other_activity, start_date: Date.today + 1.week, end_date: Date.today + 3.weeks)
      availability = build(:activity_availability, activity: activity, start_date: Date.today + 2.weeks, end_date: Date.today + 4.weeks)

      expect(availability).to be_valid
    end
  end
end
