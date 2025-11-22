require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
  end

  describe 'associations' do
    it { is_expected.to have_many(:articles).dependent(:destroy) }
    it { is_expected.to have_many(:feeds).dependent(:destroy) }
    it { is_expected.to have_one(:feed_preference).dependent(:destroy) }
  end

  describe 'callbacks' do
    it 'creates a default feed preference after creation' do
      user = create(:user)
      expect(user.feed_preference).to be_present
      expect(user.feed_preference.include_left).to be true
      expect(user.feed_preference.include_center).to be true
      expect(user.feed_preference.include_right).to be true
    end
  end

  describe '#articles' do
    it 'returns user articles' do
      user = create(:user)
      create(:article, user: user)
      create(:article, user: user)

      expect(user.articles.count).to eq(2)
    end

    it 'does not return articles from other users' do
      user1 = create(:user)
      user2 = create(:user)
      create(:article, user: user1)
      create(:article, user: user2)

      expect(user1.articles.count).to eq(1)
      expect(user2.articles.count).to eq(1)
    end
  end

  describe '#feeds' do
    it 'returns user feeds' do
      user = create(:user)
      create(:feed, user: user)
      create(:feed, user: user)

      expect(user.feeds.count).to eq(2)
    end
  end
end
