require 'rails_helper'

RSpec.describe Feed, type: :model do
  describe 'validations' do
    let(:user) { create(:user) }

    it { is_expected.to validate_presence_of(:name) }

    it 'validates uniqueness of name per user' do
      feed = create(:feed, user: user, name: 'Tech News')
      duplicate = build(:feed, user: user, name: 'Tech News')

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to include('has already been taken')
    end

    it 'allows same name for different users' do
      user2 = create(:user)
      create(:feed, user: user, name: 'Tech News')
      feed2 = build(:feed, user: user2, name: 'Tech News')

      expect(feed2).to be_valid
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'scopes' do
    let(:user) { create(:user) }
    let!(:default_feed) { create(:feed, user: user, is_default: true) }
    let!(:custom_feed) { create(:feed, user: user, is_default: false) }

    describe '.default_feed' do
      it 'returns only default feeds' do
        expect(Feed.default_feed).to include(default_feed)
        expect(Feed.default_feed).not_to include(custom_feed)
      end
    end

    describe '.custom_feeds' do
      it 'returns only non-default feeds' do
        expect(Feed.custom_feeds).to include(custom_feed)
        expect(Feed.custom_feeds).not_to include(default_feed)
      end
    end
  end

  describe '#articles' do
    let(:user) { create(:user) }
    let(:feed) { create(:feed, user: user, category: 'technology', include_left: true, include_center: false, include_right: false) }

    it 'returns filtered articles' do
      # Feed is created with: category='technology', include_left=true, include_center=false, include_right=false
      tech_left = create(:article, user: user, category: 'technology', political_leaning: :left)
      tech_center = create(:article, user: user, category: 'technology', political_leaning: :center)
      business_left = create(:article, user: user, category: 'business', political_leaning: :left)

      articles = feed.articles
      expect(articles).to include(tech_left)
      expect(articles).not_to include(tech_center) # Center is excluded by feed preferences
      expect(articles).not_to include(business_left) # Business category is excluded by feed
    end

    it 'respects political leaning preferences' do
      feed.update(include_left: true, include_center: true, include_right: false, category: nil)
      left = create(:article, user: user, political_leaning: :left)
      center = create(:article, user: user, political_leaning: :center)
      right = create(:article, user: user, political_leaning: :right)

      articles = feed.articles
      expect(articles).to include(left, center)
      expect(articles).not_to include(right)
    end

    it 'filters by country when specified' do
      # Update feed to allow all political leanings and specify country
      feed.update(country: 'us', category: nil, include_left: true, include_center: true, include_right: true)
      us_article = create(:article, user: user, country: 'us', political_leaning: :center)
      gb_article = create(:article, user: user, country: 'gb', political_leaning: :center)

      articles = feed.articles
      expect(articles).to include(us_article)
      expect(articles).not_to include(gb_article)
    end
  end
end
