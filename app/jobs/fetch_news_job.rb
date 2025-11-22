class FetchNewsJob < ApplicationJob
  queue_as :default

  def perform(user_id = nil)
    if user_id
      fetch_for_user(user_id)
    else
      # Fetch for all users
      User.find_each { |user| fetch_for_user(user.id) }
    end
  end

  private

  def fetch_for_user(user_id)
    user = User.find(user_id)
    prefs = user.feed_preference
    service = NewsApiService.new

    # Fetch articles based on user preferences
    articles_data = []

    # Fetch by categories
    prefs.categories.each do |category|
      articles_data.concat(service.fetch_articles_by_category(category))
    end

    # Fetch by countries
    prefs.countries.each do |country|
      articles_data.concat(service.fetch_articles_by_country(country))
    end

    # Save unique articles
    articles_data.uniq { |a| a[:url] }.each do |article_data|
      # Filter by political leaning preference
      leaning = article_data[:political_leaning]
      leaning_sym = leaning.is_a?(Symbol) ? leaning : leaning.to_sym

      next unless user_prefers_leaning?(prefs, leaning_sym)

      create_article(user, article_data)
    end
  end

  def user_prefers_leaning?(prefs, leaning)
    case leaning
    when :left
      prefs.include_left?
    when :right
      prefs.include_right?
    else
      prefs.include_center?
    end
  end

  def create_article(user, article_data)
    Article.find_or_create_by!(user_id: user.id, url: article_data[:url]) do |article|
      article.title = article_data[:title]
      article.description = article_data[:description]
      article.content = article_data[:content]
      article.source = article_data[:source]
      article.image_url = article_data[:image_url]
      article.author = article_data[:author]
      article.published_at = article_data[:published_at]
      article.political_leaning = article_data[:political_leaning]
      article.country = article_data[:country]
    end
  rescue StandardError => e
    Rails.logger.error("Error creating article: #{e.message}")
  end
end
