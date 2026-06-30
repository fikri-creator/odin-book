# Seed data for Odin Book development.
#
# Creates a small social graph:
# - 5 users (Alice, Bob, Carol, Dave, Eve)
# - a handful of posts per user
# - likes and comments on those posts
# - a follow graph: Alice <-> Bob accepted, Carol -> Alice pending, etc.
#
# Re-runs are idempotent: existing users are skipped, posts are added.

require 'faker'

puts "Seeding users..."

alice = User.find_or_create_by!(email: 'alice@example.com') do |u|
  u.name = 'Alice Adams'
  u.password = 'password123'
  u.password_confirmation = 'password123'
end

bob = User.find_or_create_by!(email: 'bob@example.com') do |u|
  u.name = 'Bob Brown'
  u.password = 'password123'
  u.password_confirmation = 'password123'
end

carol = User.find_or_create_by!(email: 'carol@example.com') do |u|
  u.name = 'Carol Carter'
  u.password = 'password123'
  u.password_confirmation = 'password123'
end

dave = User.find_or_create_by!(email: 'dave@example.com') do |u|
  u.name = 'Dave Davis'
  u.password = 'password123'
  u.password_confirmation = 'password123'
end

eve = User.find_or_create_by!(email: 'eve@example.com') do |u|
  u.name = 'Eve Evans'
  u.password = 'password123'
  u.password_confirmation = 'password123'
end

users = [alice, bob, carol, dave, eve]
puts "  #{User.count} users (existing kept)."

puts "Seeding posts..."
30.times do
  user = users.sample
  Post.create!(user: user, content: Faker::Lorem.paragraph(sentence_count: 2))
end
puts "  #{Post.count} posts."

puts "Seeding likes/comments..."
Post.order('RANDOM()').limit(20).each do |post|
  likers = users.sample(rand(1..3))
  likers.each { |u| Like.find_or_create_by!(user: u, post: post) }

  rand(0..2).times do
    commenter = users.sample
    Comment.create!(user: commenter, post: post, content: Faker::Lorem.sentence)
  end
end
puts "  #{Like.count} likes, #{Comment.count} comments."

puts "Seeding follow graph..."
# Alice and Bob follow each other.
Friendship.find_or_create_by!(sender: alice, receiver: bob) { |f| f.status = :accepted }
Friendship.find_or_create_by!(sender: bob,   receiver: alice) { |f| f.status = :accepted }
# Carol sent Alice a pending request.
Friendship.find_or_create_by!(sender: carol, receiver: alice) { |f| f.status = :pending }
# Dave follows Eve.
Friendship.find_or_create_by!(sender: dave, receiver: eve)   { |f| f.status = :accepted }
puts "  #{Friendship.count} friendship records."

puts "Done."
