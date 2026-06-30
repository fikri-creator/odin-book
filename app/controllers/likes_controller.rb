class LikesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_post

  # POST /posts/:post_id/like
  def create
    like = current_user.likes.find_or_initialize_by(post: @post)
    if like.save
      redirect_to @post, notice: 'Liked!'
    else
      redirect_to @post, alert: 'Could not like this post.'
    end
  end

  # DELETE /posts/:post_id/like
  def destroy
    like = current_user.likes.find_by(post: @post)
    like&.destroy
    redirect_to @post, notice: 'Unliked.'
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end
end
