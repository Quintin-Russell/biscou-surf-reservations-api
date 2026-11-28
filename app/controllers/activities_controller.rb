class ActivitiesController < ApplicationController
  before_action :require_manager_permission

  def index
    @activities = Activity.all
  end

  def show
    @activity = Activity.find(params[:id])
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  end

  def create
    @activity = CreateActivityService.perform(params: create_activity_params, created_by: current_user.id)
  rescue ActiveRecord::RecordInvalid, Exceptions::MissingParameters => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def update
    @activity = UpdateActivityService.perform(activity_id: params[:id], params: update_activity_params, updator: current_user.id)
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def destroy
    DestroyActivityService.perform(activity_id: params[:id], deleted_by: current_user.id)
    head :no_content
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  end

  def create_activity_availability
    @activity_availability = CreateActivityAvailabilityService.perform(
      activity_id: availability_create_params[:activity_id],
      start_date: availability_create_params[:start_date],
      end_date: availability_create_params[:end_date],
      cost: availability_create_params[:cost],
      created_by: current_user.id
    )
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  rescue ActiveRecord::RecordInvalid, Exceptions::MissingParameters => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def update_activity_availability
    activity_availability_id = required_param(:activity_availability_id)
    @activity_availability = UpdateActivityAvailabilityService.perform(
      activity_availability_id: activity_availability_id,
      params: availability_update_params,
      updator: current_user.id
    )
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  rescue ActiveRecord::RecordInvalid, Exceptions::MissingParameters => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def add_instructors
    @activity_instructors = AddInstructorsService.perform(
      activity_availability_id: required_param(:activity_availability_id),
      instructor_ids: required_param(:instructor_ids),
      created_by: current_user.id
    )
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  rescue ActiveRecord::RecordInvalid, Exceptions::MissingParameters => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def remove_instructors
    @activity_instructors = RemoveInstructorsService.perform(
      activity_availability_id: required_param(:activity_availability_id),
      instructor_ids: required_param(:instructor_ids),
      updator: current_user.id
    )
  rescue ActiveRecord::RecordNotFound => e
    render json: { error: e.message }, status: :not_found
  rescue ActiveRecord::RecordInvalid, Exceptions::MissingParameters => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  private

  def required_param(key)
    value = params[key]
    raise Exceptions::MissingParameters if value.blank?
    value
  end

  def create_activity_params
    permitted_params = params.permit(:name, :description, :base_cost, :duration)
    required_params = %w[name description base_cost duration]
    missing_params = required_params.reject { |req_param| permitted_params[req_param].present? }
    raise Exceptions::MissingParameters if missing_params.any?
    permitted_params
  end

  def update_activity_params
    params.permit(:name, :description, :base_cost, :duration)
  end

  def availability_create_params
    permitted_params = params.permit(:activity_id, :start_date, :end_date, :cost)
    required_params = %w[activity_id start_date end_date cost]
    missing_params = required_params.reject { |req_param| permitted_params[req_param].present? }
    raise Exceptions::MissingParameters if missing_params.any?
    permitted_params
  end

  def availability_update_params
    params.permit(:start_date, :end_date, :cost)
  end

  def require_manager_permission
    render json: { error: "Forbidden" }, status: :forbidden unless current_user.management?
  end
end
