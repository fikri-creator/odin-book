require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'Devise validations' do
    it 'is valid with a name, email, and password' do
      user = build(:user)
      expect(user).to be_valid
    end

    it 'is invalid without a name' do
      user = build(:user, name: nil)
      expect(user).not_to be_valid
      expect(user.errors[:name]).to include("can't be blank")
    end

    it 'is invalid without an email' do
      user = build(:user, email: nil)
      expect(user).not_to be_valid
    end

    it 'requires a unique email' do
      create(:user, email: 'duplicate@example.com')
      duplicate = build(:user, email: 'duplicate@example.com')
      expect(duplicate).not_to be_valid
    end

    it 'requires a password of at least 6 characters' do
      user = build(:user, password: 'short', password_confirmation: 'short')
      expect(user).not_to be_valid
    end
  end

  describe 'associations' do
    it 'has many posts' do
      assoc = described_class.reflect_on_association(:posts)
      expect(assoc.macro).to eq :has_many
    end

    it 'has many comments' do
      assoc = described_class.reflect_on_association(:comments)
      expect(assoc.macro).to eq :has_many
    end

    it 'has many likes' do
      assoc = described_class.reflect_on_association(:likes)
      expect(assoc.macro).to eq :has_many
    end

    it 'destroys dependent posts on destroy' do
      user = create(:user)
      create(:post, user: user)
      expect { user.destroy }.to change(Post, :count).by(-1)
    end
  end

  describe '.posts' do
    it 'returns posts authored by the user' do
      user  = create(:user)
      other = create(:user)
      p1 = create(:post, user: user, content: 'mine')
      create(:post, user: other, content: 'theirs')
      expect(user.posts).to contain_exactly(p1)
    end
  end

  describe 'follow helpers' do
    let(:alice) { create(:user) }
    let(:bob)   { create(:user) }

    it 'reports following? correctly' do
      expect(alice.following?(bob)).to be false
      create(:friendship, sender: alice, receiver: bob, status: :accepted)
      expect(alice.following?(bob)).to be true
    end

    it 'reports following? false for pending requests' do
      create(:friendship, sender: alice, receiver: bob, status: :pending)
      expect(alice.following?(bob)).to be false
    end

    it 'reports pending_request_to?' do
      create(:friendship, sender: alice, receiver: bob, status: :pending)
      expect(alice.pending_request_to?(bob)).to be true
      expect(alice.pending_request_from?(bob)).to be false
    end

    it 'lists pending_received_requests and pending_sent_requests' do
      sent     = create(:friendship, sender: alice, receiver: bob, status: :pending)
      received = create(:friendship, sender: bob, receiver: alice, status: :pending)
      expect(alice.pending_sent_requests).to contain_exactly(sent)
      expect(alice.pending_received_requests).to contain_exactly(received)
    end

    it '.followings returns accepted targets' do
      create(:friendship, sender: alice, receiver: bob, status: :accepted)
      expect(alice.followings).to contain_exactly(bob)
    end

    it '.followers returns accepted senders' do
      create(:friendship, sender: bob, receiver: alice, status: :accepted)
      expect(alice.followers).to contain_exactly(bob)
    end
  end

  describe '#feed_posts' do
    it 'includes my own posts' do
      me  = create(:user)
      own = create(:post, user: me, content: 'me')
      expect(me.feed_posts).to include(own)
    end

    it 'includes posts from accepted followings' do
      me   = create(:user)
      them = create(:user)
      create(:friendship, sender: me, receiver: them, status: :accepted)
      their_post = create(:post, user: them, content: 'theirs')
      expect(me.feed_posts).to include(their_post)
    end

    it 'excludes posts from pending or non-followed users' do
      me   = create(:user)
      them = create(:user)
      create(:friendship, sender: me, receiver: them, status: :pending)
      their_post = create(:post, user: them, content: 'theirs')
      expect(me.feed_posts).not_to include(their_post)
    end
  end

  describe '#gravatar_url' do
    it 'returns a gravatar URL containing the md5 hash of the email' do
      user = build(:user, email: 'foo@bar.com')
      expected = Digest::MD5.hexdigest('foo@bar.com')
      expect(user.gravatar_url).to include(expected)
    end
  end
end
