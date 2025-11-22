require 'rails_helper'

RSpec.describe FeedPreference, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'categories attribute' do
    let(:user) { create(:user) }
    let(:preference) { user.feed_preference }

    it 'stores categories as JSON' do
      preference.update(categories: ['business', 'technology'])
      expect(preference.categories).to eq(['business', 'technology'])
    end

    it 'defaults to empty array if not set' do
      preference.update(categories: nil)
      expect(preference.categories).to eq([])
    end

    it 'handles array assignment correctly' do
      categories = ['health', 'sports']
      preference.update(categories: categories)
      expect(preference.reload.categories).to eq(categories)
    end
  end

  describe 'countries attribute' do
    let(:user) { create(:user) }
    let(:preference) { user.feed_preference }

    it 'stores countries as JSON' do
      preference.update(countries: ['us', 'gb', 'ca'])
      expect(preference.countries).to eq(['us', 'gb', 'ca'])
    end

    it 'defaults to empty array if not set' do
      preference.update(countries: nil)
      expect(preference.countries).to eq([])
    end

    it 'handles array assignment correctly' do
      countries = ['fr', 'de']
      preference.update(countries: countries)
      expect(preference.reload.countries).to eq(countries)
    end
  end

  describe 'political leaning preferences' do
    let(:user) { create(:user) }
    let(:preference) { user.feed_preference }

    it 'has include_left, include_center, include_right boolean flags' do
      expect(preference).to have_attributes(
        include_left: true,
        include_center: true,
        include_right: true
      )
    end

    it 'can update political leaning preferences' do
      preference.update(include_left: true, include_center: false, include_right: true)
      expect(preference.reload).to have_attributes(
        include_left: true,
        include_center: false,
        include_right: true
      )
    end
  end
end
