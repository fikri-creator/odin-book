require 'rails_helper'

RSpec.describe Comment, type: :model do
  describe 'validations' do
    it 'is valid with a user, post, and content' do
      expect(build(:comment)).to be_valid
    end

    it 'is invalid without content' do
      c = build(:comment, content: nil)
      expect(c).not_to be_valid
    end

    it 'is invalid without a user' do
      c = build(:comment, user: nil)
      expect(c).not_to be_valid
    end

    it 'is invalid without a post' do
      c = build(:comment, post: nil)
      expect(c).not_to be_valid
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
