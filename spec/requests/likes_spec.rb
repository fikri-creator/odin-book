require 'rails_helper'

RSpec.describe 'Likes', type: :request do
  let(:user) { create(:user) }
  let(:post_record) { create(:post) }

  describe 'POST /posts/:post_id/like' do
    it 'requires sign-in' do
      post post_like_path(post_record)
      expect(response).to redirect_to(new_user_session_path)
    end

    it 'creates a like for a signed-in user' do
      sign_in user
      expect { post post_like_path(post_record) }.to change(post_record.likes, :count).by(1)
    end

    it 'is idempotent — re-liking does not create a duplicate' do
      sign_in user
      post post_like_path(post_record)
      post post_like_path(post_record)
      expect(post_record.likes.count).to eq(1)
    end
  end

  describe 'DELETE /posts/:post_id/like' do
    it 'removes an existing like' do
      sign_in user
      create(:like, user: user, post: post_record)
      expect { delete post_like_path(post_record) }.to change(post_record.likes, :count).by(-1)
    end
  end
end
