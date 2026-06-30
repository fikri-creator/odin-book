class Post < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy
  has_many :likes,    dependent: :destroy

  validates :content, presence: true, length: { maximum: 1000 }

  scope :recent, -> { order(created_at: :desc) }

  # Convenience: did `user` like this post?
  def liked_by?(user)
    return false if user.nil?
    likes.exists?(user_id: user.id)
  end
end
