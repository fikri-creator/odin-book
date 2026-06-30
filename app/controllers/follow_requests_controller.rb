class FollowRequestsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_target_user, only: [:create, :destroy]

  # POST /users/:id/follow  (or /users/:id/follow_requests)
  def create
    return redirect_back(fallback_location: users_path, alert: "You can't follow yourself.") if @target == current_user
    return redirect_back(fallback_location: users_path, notice: 'Already following.') if current_user.following?(@target)

    # Reuse any prior declined request to avoid clobbering the unique index.
    existing = Friendship.find_by(sender_id: current_user.id, receiver_id: @target.id)
    if existing
      existing.update!(status: :pending)
    else
      Friendship.create!(sender: current_user, receiver: @target, status: :pending)
    end
    redirect_back(fallback_location: users_path, notice: "Follow request sent to #{@target.name}.")
  end

  # DELETE /users/:id/follow  (or /users/:id/follow_requests)
  # Unfollow: deletes an accepted friendship, or cancels a pending request.
  def destroy
    f = Friendship.find_by(sender_id: current_user.id, receiver_id: @target.id)
    f ||= Friendship.find_by(sender_id: @target.id, receiver_id: current_user.id)
    f&.destroy
    redirect_back(fallback_location: users_path, notice: "Unfollowed #{@target.name}.")
  end

  # PATCH /users/:id/follow_requests/accept
  def accept
    f = Friendship.find_by(sender_id: target_id, receiver_id: current_user.id, status: :pending)
    if f
      f.update!(status: :accepted)
      redirect_back(fallback_location: users_path, notice: "Accepted follow request from #{f.sender.name}.")
    else
      redirect_back(fallback_location: users_path, alert: 'No pending request from that user.')
    end
  end

  # PATCH /users/:id/follow_requests/decline
  def decline
    f = Friendship.find_by(sender_id: target_id, receiver_id: current_user.id, status: :pending)
    if f
      f.update!(status: :declined)
      redirect_back(fallback_location: users_path, notice: "Declined follow request from #{f.sender.name}.")
    else
      redirect_back(fallback_location: users_path, alert: 'No pending request from that user.')
    end
  end

  private

  # The route uses :id (member route on /users/:id/...). The follow_user_path
  # and friends have their own URL helpers that map to the same controller
  # action, but the param key is always :id here.
  def set_target_user
    @target = User.find(params[:id])
  end

  def target_id
    params[:id]
  end
end
