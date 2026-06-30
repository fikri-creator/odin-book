require 'rails_helper'

RSpec.describe 'Comments', type: :request do
  let(:user) { create(:user) }
  let(:post_record) { create(:post) }

  describe 'POST /posts/:post_id/comments' do
    it 'requires sign-in' do
      post post_comments_path(post_record), params: { comment: { content: 'hi' } }
      expect(response).to redirect_to(new_user_session_path)
    end

    it 'creates a comment for a signed-in user' do
      sign_in user
      expect {
        post post_comments_path(post_record), params: { comment: { content: 'nice post' } }
      }.to change(post_record.comments, :count).by(1)
    end

    it 'rejects blank content' do
      sign_in user
      expect {
        post post_comments_path(post_record), params: { comment: { content: '' } }
      }.not_to change(Comment, :count)
    end
  end

  describe 'DELETE /posts/:post_id/comments/:id' do
    it 'lets the author delete their own comment' do
      sign_in user
      c = create(:comment, post: post_record, user: user)
      expect { delete post_comment_path(post_record, c) }.to change(Comment, :count).by(-1)
    end

    it 'forbids deleting someone else\'s comment' do
      sign_in user
      other_comment = create(:comment, post: post_record)
      expect { delete post_comment_path(post_record, other_comment) }.not_to change(Comment, :count)
    end
  end
end
