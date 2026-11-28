require 'rails_helper'

RSpec.describe 'Activities', type: :request do
  let(:password) { 'Password123!' }
  let!(:manager) { create(:user, permission: UserPermissionsConstants::MANAGER_PERMISSION, password: password) }
  let!(:employee_user) { create(:user, permission: UserPermissionsConstants::EMPLOYEE_PERMISSION, password: password) }
  let!(:guest_user) { create(:user, permission: UserPermissionsConstants::GUEST_PERMISSION, password: password) }

  def login_as(user)
    post '/auth/login', params: { email: user.email, password: password }, as: :json
  end

  let(:valid_attributes) do
    {
      name: 'Surf Lesson',
      description: 'Beginner surf lesson',
      base_cost: 50.0,
      duration: 1.5
    }
  end

  describe 'GET /activities' do
    context 'when authenticated as a manager' do
      before { login_as(manager) }

      it 'returns all activities' do
        create(:activity)
        get '/activities'

        expect(response).to have_http_status(:ok)
        expect(response.parsed_body.size).to eq(1)
      end
    end

    context 'when authenticated as a non-manager' do
      before { login_as(employee_user) }

      it 'returns forbidden' do
        get '/activities'
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'when unauthenticated' do
      it 'returns unauthorized' do
        get '/activities'
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'GET /activities/:id' do
    before { login_as(manager) }

    it 'returns the activity' do
      activity = create(:activity)
      get "/activities/#{activity.id}"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body['id']).to eq(activity.id)
    end

    it 'returns 404 for a missing activity' do
      get "/activities/#{SecureRandom.uuid}"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST /activities' do
    before { login_as(manager) }

    context 'with valid parameters' do
      it 'creates an activity' do
        expect { post '/activities', params: valid_attributes, as: :json }.to change(Activity, :count).by(1)
        expect(response).to have_http_status(:ok)
        expect(response.parsed_body).to include('name' => 'Surf Lesson', 'base_cost' => '50.0')
      end

      it 'publishes an ActivityCreatedEvent' do
        expect { post '/activities', params: valid_attributes, as: :json }
          .to change(Events::Activities::ActivityCreatedEvent, :count).by(1)
      end
    end

    context 'with missing parameters' do
      it 'returns 422' do
        post '/activities', params: valid_attributes.except(:name), as: :json
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe 'PATCH /activities/:id' do
    before { login_as(manager) }

    it 'updates the activity' do
      activity = create(:activity)
      patch "/activities/#{activity.id}", params: { name: 'Updated name' }, as: :json

      expect(response).to have_http_status(:ok)
      expect(activity.reload.name).to eq('Updated name')
    end

    it 'returns 404 for a missing activity' do
      patch "/activities/#{SecureRandom.uuid}", params: { name: 'x' }, as: :json
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'DELETE /activities/:id' do
    before { login_as(manager) }

    it 'destroys the activity' do
      activity = create(:activity)
      expect { delete "/activities/#{activity.id}" }.to change(Activity, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe 'POST /activities/create_activity_availability' do
    before { login_as(manager) }

    let(:activity) { create(:activity) }

    it 'creates an availability' do
      post '/activities/create_activity_availability', params: {
        activity_id: activity.id,
        start_date: Date.today + 1.week,
        end_date: Date.today + 2.weeks,
        cost: 75.0
      }, as: :json

      expect(response).to have_http_status(:ok)
      expect(activity.activity_availabilities.count).to eq(1)
    end

    it 'rejects an overlapping date range' do
      create(:activity_availability, activity: activity, start_date: Date.today + 1.week, end_date: Date.today + 3.weeks)

      post '/activities/create_activity_availability', params: {
        activity_id: activity.id,
        start_date: Date.today + 2.weeks,
        end_date: Date.today + 4.weeks,
        cost: 75.0
      }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PATCH /activities/update_activity_availability' do
    before { login_as(manager) }

    it 'updates the availability' do
      availability = create(:activity_availability)

      patch '/activities/update_activity_availability', params: {
        activity_availability_id: availability.id,
        cost: 99.0
      }, as: :json

      expect(response).to have_http_status(:ok)
      expect(availability.reload.cost.to_f).to eq(99.0)
    end
  end

  describe 'POST /activities/add_instructors' do
    before { login_as(manager) }

    it 'adds eligible instructors' do
      availability = create(:activity_availability)

      post '/activities/add_instructors', params: {
        activity_availability_id: availability.id,
        instructor_ids: [employee_user.id]
      }, as: :json

      expect(response).to have_http_status(:ok)
      expect(availability.activity_instructors.count).to eq(1)
    end

    it 'rejects a user without an employee-eligible permission with 422' do
      availability = create(:activity_availability)

      post '/activities/add_instructors', params: {
        activity_availability_id: availability.id,
        instructor_ids: [guest_user.id]
      }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(availability.activity_instructors.count).to eq(0)
    end

    it 'rejects a duplicate instructor via the unique index' do
      availability = create(:activity_availability)
      create(:activity_instructor, activity_availability: availability, user: employee_user)

      post '/activities/add_instructors', params: {
        activity_availability_id: availability.id,
        instructor_ids: [employee_user.id]
      }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'DELETE /activities/remove_instructors' do
    before { login_as(manager) }

    it 'removes instructors' do
      availability = create(:activity_availability)
      create(:activity_instructor, activity_availability: availability, user: employee_user)

      delete '/activities/remove_instructors', params: {
        activity_availability_id: availability.id,
        instructor_ids: [employee_user.id]
      }, as: :json

      expect(response).to have_http_status(:ok)
      expect(availability.activity_instructors.count).to eq(0)
    end
  end
end
