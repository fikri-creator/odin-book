class CreateLikes < ActiveRecord::Migration[6.1]
  def change
    create_table :likes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true

      t.timestamps
    end

    # A user can only like a given post once.
    add_index :likes, [:user_id, :post_id], unique: true
  end
end
