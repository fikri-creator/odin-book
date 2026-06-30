require 'rails_helper'

RSpec.describe Post, type: :model do
  describe 'validations' do
    it 'is valid with a user and content' do
      expect(build(:post)).to be_valid
    end

    it 'is invalid without content' do
      post = build(:post, content: nil)
      expect(post).not_to be_valid
      expect(post.errors[:content]).to include("can't be blank")
    end

    it 'is invalid without a user' do
      post = build(:post, user: nil)
      expect(post).not_to be_valid
    end
  end

  describe 'associations' do
    it 'belongs to a user' do
      assoc = described_class.reflect_on_association(:user)
      expect(assoc.macro).to eq :belongs_to
    end

    it 'has many comments' do
      assoc = described_class.reflect_on_association(:comments)
      expect(assoc.macro).to eq :has_many
    end

    it 'has many likes' do
      assoc = described_class.reflect_on_association(:likes)
      expect(assoc.macro).to eq :has_many
    end
  end

  describe '#liked_by?' do
    it 'returns true if the user has liked the post' do
      post = create(:post)
      user = create(:user)
      create(:like, post: post, user: user)
      expect(post.liked_by?(user)).to be true
    end

    it 'returns false otherwise' do
      post = create(:post)
      user = create(:user)
      expect(post.liked_by?(user)).to be false
    end

    it 'returns false for nil user' do
      post = create(:post)
      expect(post.liked_by?(nil)).to be false
    end
  end

  describe 'comment_count helpers' do
    it 'destroys dependent comments' do
      post = create(:post)
      create(:comment, post: post)
      expect { post.destroy }.to change(Comment, :count).by(-1)
    end
  end
end
