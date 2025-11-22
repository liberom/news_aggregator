class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :articles, dependent: :destroy
  has_many :feeds, dependent: :destroy
  has_one :feed_preference, dependent: :destroy

  after_create :create_default_feed_preference

  private

  def create_default_feed_preference
    build_feed_preference(
      include_left: true,
      include_center: true,
      include_right: true,
      categories: %w[general business health science sports technology].to_json,
      countries: %w[us uk ca].to_json
    ).save
  end
end
