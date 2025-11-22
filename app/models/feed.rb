class Feed < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :name, uniqueness: { scope: :user_id }

  scope :default_feed, -> { where(is_default: true) }
  scope :custom_feeds, -> { where(is_default: false) }

  def articles
    articles = Article.where(user: user)
    articles = articles.by_category(category) if category.present?
    articles = articles.by_country(country) if country.present?

    # Filter by political leaning preferences (convert enum values to integers for querying)
    leanings = []
    leanings << Article.political_leanings[:left] if include_left
    leanings << Article.political_leanings[:center] if include_center
    leanings << Article.political_leanings[:right] if include_right

    articles = articles.where(political_leaning: leanings) if leanings.present?
    articles = articles.where('title ILIKE ? OR description ILIKE ?', "%#{query}%", "%#{query}%") if query.present?
    articles.recent
  end
end
