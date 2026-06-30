require 'rails_helper'

RSpec.describe 'FollowRequests', type: :request do
  let(:me)   { create(:user) }
  let(:them) { create(:user) }

  describe 'POST /users/:id/follow' do
    it 'creates a pending friendship from me to them' do
      sign_in me
      expect {
        post follow_user_path(them)
      }.to change { Friendship.where(sender: me, receiver: them).count }.by(1)
    end

    it 'rejects self-follow' do
      sign_in me
      post follow_user_path(me)
      expect(Friendship.where(sender: me, receiver: me)).to be_empty
    end

    it 'is idempotent' do
      sign_in me
      post follow_user_path(them)
      post follow_user_path(them)
      expect(Friendship.where(sender: me, receiver: them).count).to eq(1)
    end
  end

  describe 'DELETE /users/:id/follow' do
    it 'unfollows an accepted follow' do
      sign_in me
      Friendship.create!(sender: me, receiver: them, status: :accepted)
      expect { delete follow_user_path(them) }.to change(Friendship, :count).by(-1)
    end

    it 'cancels a pending follow request I sent' do
      sign_in me
      Friendship.create!(sender: me, receiver: them, status: :pending)
      expect { delete follow_user_path(them) }.to change(Friendship, :count).by(-1)
    end
  end

  describe 'PATCH /users/:id/follow_requests/accept' do
    it 'accepts a pending follow request' do
      sign_in me
      f = Friendship.create!(sender: them, receiver: me, status: :pending)
      patch accept_follow_request_user_path(them)
      f.reload
      expect(f.status).to eq('accepted')
    end
  end

  describe 'PATCH /users/:id/follow_requests/decline' do
    it 'declines a pending follow request' do
      sign_in me
      f = Friendship.create!(sender: them, receiver: me, status: :pending)
      patch decline_follow_request_user_path(them)
      f.reload
      expect(f.status).to eq('declined')
    end
  end
end
