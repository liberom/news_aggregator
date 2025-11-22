require 'rails_helper'

RSpec.describe Article, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:url) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:political_leaning).with_values(left: 0, center: 1, right: 2) }
  end

  describe 'scopes' do
    let(:user) { create(:user) }
    let!(:left_article) { create(:article, user: user, political_leaning: :left) }
    let!(:center_article) { create(:article, user: user, political_leaning: :center) }
    let!(:right_article) { create(:article, user: user, political_leaning: :right) }
    let!(:us_article) { create(:article, user: user, country: 'us') }
    let!(:gb_article) { create(:article, user: user, country: 'gb') }
    let!(:tech_article) { create(:article, user: user, category: 'technology') }
    let!(:business_article) { create(:article, user: user, category: 'business') }
    let!(:saved_article) { create(:article, user: user, saved_at: Time.current) }
    let!(:unsaved_article) { create(:article, user: user, saved_at: nil) }

    describe '.by_political_leaning' do
      it 'filters articles by left leaning' do
        expect(Article.by_political_leaning(:left)).to include(left_article)
        expect(Article.by_political_leaning(:left)).not_to include(center_article)
      end

      it 'filters articles by center leaning' do
        expect(Article.by_political_leaning(:center)).to include(center_article)
      end

      it 'filters articles by right leaning' do
        expect(Article.by_political_leaning(:right)).to include(right_article)
      end
    end

    describe '.by_country' do
      it 'filters articles by country' do
        expect(Article.by_country('us')).to include(us_article)
        expect(Article.by_country('us')).not_to include(gb_article)
      end
    end

    describe '.by_category' do
      it 'filters articles by category' do
        expect(Article.by_category('technology')).to include(tech_article)
        expect(Article.by_category('technology')).not_to include(business_article)
      end
    end

    describe '.recent' do
      it 'orders articles by published_at descending' do
        old_article = create(:article, user: user, published_at: 1.week.ago)
        new_article = create(:article, user: user, published_at: Time.current)

        expect(Article.recent.first).to eq(new_article)
        expect(Article.recent.last).to eq(old_article)
      end
    end

    describe '.saved' do
      it 'returns only saved articles' do
        expect(Article.saved).to include(saved_article)
        expect(Article.saved).not_to include(unsaved_article)
      end
    end

    describe '.unsaved' do
      it 'returns only unsaved articles' do
        expect(Article.unsaved).to include(unsaved_article)
        expect(Article.unsaved).not_to include(saved_article)
      end
    end
  end

  describe 'uniqueness' do
    let(:user) { create(:user) }
    let(:url) { 'https://example.com/article' }

    it 'prevents duplicate URLs for the same user' do
      create(:article, user: user, url: url)
      expect { create(:article, user: user, url: url) }.to raise_error(ActiveRecord::RecordInvalid)
    end

    it 'allows same URL for different users' do
      user2 = create(:user)
      create(:article, user: user, url: url)
      expect { create(:article, user: user2, url: url) }.not_to raise_error
    end
  end
end
