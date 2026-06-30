require 'rails_helper'

RSpec.describe Like, type: :model do
  describe 'validations' do
    it 'is valid with a user and a post' do
      expect(build(:like)).to be_valid
    end

    it 'rejects duplicate (user, post) pairs' do
      like = create(:like)
      duplicate = build(:like, user: like.user, post: like.post)
      expect(duplicate).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to a user' do
      expect(described_class.reflect_on_association(:user).macro).to eq :belongs_to
    end

    it 'belongs to a post' do
      expect(described_class.reflect_on_association(:post).macro).to eq :belongs_to
    end
  end
end
