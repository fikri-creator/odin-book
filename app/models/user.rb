class User < ApplicationRecord
  # Devise modules: database_authenticatable (login + bcrypt),
  # registerable (sign-up + account edit), recoverable (forgot password),
  # rememberable (cookies), validatable (email/password validations).
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :posts,    dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :likes,    dependent: :destroy
  has_many :liked_posts, through: :likes, source: :post

  # Friendships where I am the sender (I sent the request)
  has_many :sent_friendships,     class_name: 'Friendship', foreign_key: 'sender_id',   dependent: :destroy
  # Friendships where I am the receiver (someone sent ME a request)
  has_many :received_friendships, class_name: 'Friendship', foreign_key: 'receiver_id', dependent: :destroy

  validates :name, presence: true, length: { maximum: 50 }

  # Send a welcome email after a user is created.
  # We use after_create_commit so the email only fires once the user is
  # fully persisted (Devise can otherwise fail to find the user mid-transaction).
  after_create_commit :send_welcome_email

  def send_welcome_email
    UserMailer.welcome_email(self).deliver_now
  end

  # --- Followers (people who follow ME) ---
  def followers
    User.joins(:sent_friendships).where(friendships: { receiver_id: id, status: Friendship.statuses[:accepted] })
  end

  # --- Followings (people I follow) ---
  def followings
    User.joins(:received_friendships).where(friendships: { sender_id: id, status: Friendship.statuses[:accepted] })
  end

  def pending_received_requests
    Friendship.where(receiver_id: id, status: Friendship.statuses[:pending])
  end

  def pending_sent_requests
    Friendship.where(sender_id: id, status: Friendship.statuses[:pending])
  end

  # Is `other_user` an accepted follow of mine?
  def following?(other_user)
    return false if other_user.nil?
    Friendship.accepted.exists?(sender_id: id, receiver_id: other_user.id)
  end

  # Is there a pending request from me to `other_user`?
  def pending_request_to?(other_user)
    return false if other_user.nil?
    Friendship.pending.exists?(sender_id: id, receiver_id: other_user.id)
  end

  # Did `other_user` send ME a pending request?
  def pending_request_from?(other_user)
    return false if other_user.nil?
    Friendship.pending.exists?(sender_id: other_user.id, receiver_id: id)
  end

  # Posts to show in my feed: my own + accepted followings'
  def feed_posts
    Post.where(user_id: followings.pluck(:id) + [id]).order(created_at: :desc)
  end

  # Gravatar URL for the email address
  def gravatar_url(size: 200)
    hash = Digest::MD5.hexdigest(email.strip.downcase)
    "https://www.gravatar.com/avatar/#{hash}?s=#{size}&d=identicon"
  end
end
