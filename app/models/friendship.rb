class Friendship < ApplicationRecord
  belongs_to :sender,   class_name: 'User'
  belongs_to :receiver, class_name: 'User'

  # Status enum: 0 = pending, 1 = accepted, 2 = declined
  enum status: { pending: 0, accepted: 1, declined: 2 }

  validates :sender_id, uniqueness: { scope: :receiver_id }
  validate  :no_self_friendship

  private

  def no_self_friendship
    errors.add(:receiver, "can't be the same as sender") if sender_id == receiver_id
  end
end
