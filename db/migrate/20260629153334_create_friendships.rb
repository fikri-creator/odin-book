class CreateFriendships < ActiveRecord::Migration[6.1]
  def change
    create_table :friendships do |t|
      t.references :sender,   null: false, foreign_key: { to_table: :users }
      t.references :receiver, null: false, foreign_key: { to_table: :users }
      t.integer    :status,   null: false, default: 0
      # 0 = pending, 1 = accepted, 2 = declined (kept for audit trail)

      t.timestamps
    end

    # Two users can only have ONE friendship record between them, ever.
    add_index :friendships, [:sender_id, :receiver_id], unique: true
  end
end
