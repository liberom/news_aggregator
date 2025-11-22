class Article < ApplicationRecord
  belongs_to :user

  enum :political_leaning, { left: 0, center: 1, right: 2 }

  scope :by_political_leaning, ->(leaning) { where(political_leaning: leaning) }
  scope :by_country, ->(country) { where(country: country) }
  scope :by_category, ->(category) { where(category: category) }
  scope :recent, -> { order(published_at: :desc) }
  scope :saved, -> { where.not(saved_at: nil) }
  scope :unsaved, -> { where(saved_at: nil) }

  validates :title, :url, presence: true
  validates :url, uniqueness: { scope: :user_id }
end
