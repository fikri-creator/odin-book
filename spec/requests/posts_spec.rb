require 'rails_helper'

RSpec.describe 'Posts', type: :request do
  let(:user)    { create(:user) }
  let(:other)   { create(:user) }
  let(:my_post) { create(:post, user: user, content: 'mine') }
  let(:their_post) { create(:post, user: other, content: 'theirs') }

  describe 'GET /posts (feed)' do
    it 'redirects to sign-in when not signed in' do
      get posts_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it 'shows my own posts when signed in' do
      sign_in user
      my_post
      get posts_path
      expect(response.body).to include('mine')
    end

    it 'shows posts from people I follow' do
      sign_in user
      Friendship.create!(sender: user, receiver: other, status: :accepted)
      their_post
      get posts_path
      expect(response.body).to include('theirs')
    end

    it 'does NOT show posts from people I do not follow' do
      sign_in user
      their_post
      get posts_path
      expect(response.body).not_to include('theirs')
    end
  end

  describe 'GET /posts/:id' do
    it 'works for any visitor (not gated by authenticate_user!)' do
      get post_path(my_post)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('mine')
    end
  end

  describe 'GET /posts/new' do
    it 'requires sign-in' do
      get new_post_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it 'renders the form for a signed-in user' do
      sign_in user
      get new_post_path
      expect(response.body).to include('New post')
    end
  end

  describe 'POST /posts' do
    it 'requires sign-in' do
      post posts_path, params: { post: { content: 'hi' } }
      expect(response).to redirect_to(new_user_session_path)
    end

    it 'creates a post for a signed-in user with valid params' do
      sign_in user
      expect {
        post posts_path, params: { post: { content: 'hello world' } }
      }.to change(user.posts, :count).by(1)
      expect(response).to redirect_to(Post.last)
    end

    it 'rejects an empty post' do
      sign_in user
      expect {
        post posts_path, params: { post: { content: '' } }
      }.not_to change(Post, :count)
    end
  end

  describe 'DELETE /posts/:id' do
    it 'lets the author delete their own post' do
      sign_in user
      my_post
      expect { delete post_path(my_post) }.to change(user.posts, :count).by(-1)
    end

    it 'forbids deleting someone else\'s post' do
      sign_in user
      their_post
      expect { delete post_path(their_post) }.not_to change(Post, :count)
    end
  end
end
