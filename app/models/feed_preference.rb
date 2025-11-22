class FeedPreference < ApplicationRecord
  belongs_to :user

  before_save :ensure_json_arrays

  def categories
    super.present? ? JSON.parse(super) : []
  end

  def categories=(value)
    super(value.is_a?(Array) ? value.to_json : value)
  end

  def countries
    super.present? ? JSON.parse(super) : []
  end

  def countries=(value)
    super(value.is_a?(Array) ? value.to_json : value)
  end

  private

  def ensure_json_arrays
    self.categories = [] if categories.blank?
    self.countries = [] if countries.blank?
  end
end
