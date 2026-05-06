class UsersController < ApplicationController
  def create
    response = user_service.create_user(
      email: params[:email],
      full_name: params[:fullName] || params[:full_name]
    )
    render json: response, status: :created
  end

  def index
    users = user_service.get_all_users
    render json: users
  end

  def show
    response = user_service.get_user_by_id(params[:id].to_i)
    render json: response
  end

  private

  def user_service
    @user_service ||= UserService.new
  end
end
