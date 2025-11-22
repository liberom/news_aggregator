namespace :news do
  desc 'Fetch news articles from NewsAPI for all users'
  task fetch_all: :environment do
    puts "Fetching news for all users..."
    User.find_each do |user|
      puts "  Fetching for #{user.email}..."
      FetchNewsJob.perform_now(user.id)
    end
    puts "✅ Done!"
  end

  desc 'Fetch news articles for a specific user'
  task :fetch_user, [:user_id] => :environment do |t, args|
    user_id = args[:user_id]
    unless user_id
      puts "❌ Usage: rails news:fetch_user[user_id]"
      puts "Example: rails news:fetch_user[1]"
      exit 1
    end

    user = User.find(user_id)
    puts "Fetching news for #{user.email}..."
    FetchNewsJob.perform_now(user.id)
    puts "✅ Done! Fetched #{user.articles.count} articles total"
  end

  desc 'Fetch news and show summary'
  task fetch_with_summary: :environment do
    User.find_each do |user|
      before_count = user.articles.count
      FetchNewsJob.perform_now(user.id)
      after_count = user.articles.count
      new_articles = after_count - before_count
      puts "#{user.email}: #{new_articles} new articles (#{after_count} total)"
    end
  end
end
