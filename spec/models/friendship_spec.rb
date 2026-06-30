require 'rails_helper'

RSpec.describe Friendship, type: :model do
  describe 'validations' do
    it 'is valid with a sender and a receiver' do
      sender   = create(:user)
      receiver = create(:user)
      f = build(:friendship, sender: sender, receiver: receiver)
      expect(f).to be_valid
    end

    it 'is invalid when sender == receiver' do
      user = create(:user)
      f = build(:friendship, sender: user, receiver: user)
      expect(f).not_to be_valid
    end

    it 'is invalid for duplicate (sender, receiver) pairs' do
      alice = create(:user)
      bob   = create(:user)
      create(:friendship, sender: alice, receiver: bob)
      duplicate = build(:friendship, sender: alice, receiver: bob)
      expect(duplicate).not_to be_valid
    end
  end

  describe 'associations' do
    it 'sender belongs_to User' do
      expect(described_class.reflect_on_association(:sender).macro).to eq :belongs_to
    end

    it 'receiver belongs_to User' do
      expect(described_class.reflect_on_association(:receiver).macro).to eq :belongs_to
    end
  end

  describe 'status enum' do
    it 'defaults to pending' do
      f = build(:friendship)
      expect(f.status).to eq 'pending'
    end

    it 'supports accepted' do
      f = build(:friendship, status: :accepted)
      expect(f.status).to eq 'accepted'
      expect(f.accepted?).to be true
    end

    it 'supports declined' do
      f = build(:friendship, status: :declined)
      expect(f.declined?).to be true
    end
  end
end
