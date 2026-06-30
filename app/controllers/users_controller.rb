class UsersController < ApplicationController
  before_action :authenticate_user!

  # GET /users
  def index
    @users = User.where.not(id: current_user.id).order(:name)
  end

  # GET /users/:id
  def show
    @user = User.find(params[:id])
    @posts = @user.posts.recent
  end
end
