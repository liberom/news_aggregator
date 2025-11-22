# Create test users
test_users = [
  { email: 'demo@example.com', password: 'password123', password_confirmation: 'password123' },
  { email: 'user1@example.com', password: 'password123', password_confirmation: 'password123' },
  { email: 'user2@example.com', password: 'password123', password_confirmation: 'password123' }
]

test_users.each do |user_data|
  User.find_or_create_by!(email: user_data[:email]) do |user|
    user.password = user_data[:password]
    user.password_confirmation = user_data[:password_confirmation]
  end
end

puts "✅ Created #{User.count} test users"

# Create sample feeds for the first user
if User.any?
  user = User.first

  feeds_data = [
    { name: 'Technology News', category: 'technology', include_left: true, include_center: true, include_right: true, is_default: true },
    { name: 'Business Updates', category: 'business', include_left: true, include_center: true, include_right: true },
    { name: 'US Politics Left', country: 'us', include_left: true, include_center: false, include_right: false },
    { name: 'UK News Center', country: 'gb', include_left: true, include_center: true, include_right: true }
  ]

  feeds_data.each do |feed_data|
    Feed.find_or_create_by!(user_id: user.id, name: feed_data[:name]) do |feed|
      feed.category = feed_data[:category] if feed_data[:category]
      feed.country = feed_data[:country] if feed_data[:country]
      feed.include_left = feed_data[:include_left]
      feed.include_center = feed_data[:include_center]
      feed.include_right = feed_data[:include_right]
      feed.is_default = feed_data[:is_default] || false
    end
  end

  puts "✅ Created #{user.feeds.count} sample feeds for #{user.email}"
end
