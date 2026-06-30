class PostsController < ApplicationController
  before_action :authenticate_user!, except: [:show]
  before_action :set_post, only: [:show, :destroy]
  before_action :authorize_user!, only: [:destroy]

  # GET /posts
  # The feed: posts from me and from users I follow.
  def index
    @posts = current_user.feed_posts
  end

  # GET /posts/:id
  def show
    @comments = @post.comments.recent.includes(:user)
  end

  # GET /posts/new
  def new
    @post = current_user.posts.build
  end

  # POST /posts
  def create
    @post = current_user.posts.build(post_params)
    if @post.save
      redirect_to @post, notice: 'Post was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # DELETE /posts/:id
  def destroy
    @post.destroy
    redirect_to posts_path, notice: 'Post deleted.'
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def authorize_user!
    redirect_to posts_path, alert: 'Not authorized.' unless @post.user == current_user
  end

  def post_params
    params.require(:post).permit(:content)
  end
end
