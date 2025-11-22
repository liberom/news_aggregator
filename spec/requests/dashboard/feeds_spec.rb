require 'rails_helper'

RSpec.describe 'Dashboard::Feeds', type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  describe 'GET /dashboard/feeds' do
    it 'returns feeds for the signed-in user' do
      create_list(:feed, 3, user: user)
      get dashboard_feeds_path
      expect(response).to have_http_status(200)
      expect(assigns(:feeds).count).to eq(3)
    end

    it 'does not show other users feeds' do
      other_user = create(:user)
      create_list(:feed, 2, user: user)
      create_list(:feed, 2, user: other_user)

      get dashboard_feeds_path
      expect(assigns(:feeds).count).to eq(2)
    end
  end

  describe 'GET /dashboard/feeds/:id' do
    let(:feed) { create(:feed, user: user) }

    it 'displays feed with articles' do
      create_list(:article, 5, user: user)
      get dashboard_feed_path(feed)
      expect(response).to have_http_status(200)
      expect(assigns(:feed)).to eq(feed)
    end

    it 'returns 404 for other users feeds' do
      other_user = create(:user)
      other_feed = create(:feed, user: other_user)
      get dashboard_feed_path(other_feed)
      expect(response).to have_http_status(404)
    end
  end

  describe 'POST /dashboard/feeds' do
    it 'creates a new feed' do
      feed_params = {
        feed: {
          name: 'Tech News',
          category: 'technology',
          include_left: true,
          include_center: true,
          include_right: false
        }
      }

      expect {
        post dashboard_feeds_path, params: feed_params
      }.to change(Feed, :count).by(1)

      expect(response).to redirect_to(dashboard_feeds_path)
    end

    it 'associates feed with current user' do
      post dashboard_feeds_path, params: {
        feed: {
          name: 'My Feed',
          category: 'business',
          include_left: true,
          include_center: true,
          include_right: true
        }
      }

      expect(user.feeds.last.name).to eq('My Feed')
    end

    it 'validates required fields' do
      post dashboard_feeds_path, params: {
        feed: { name: '', category: 'technology' }
      }

      expect(response).to have_http_status(422)
    end
  end

  describe 'PUT /dashboard/feeds/:id' do
    let(:feed) { create(:feed, user: user, name: 'Old Name') }

    it 'updates the feed' do
      put dashboard_feed_path(feed), params: {
        feed: { name: 'New Name' }
      }

      expect(feed.reload.name).to eq('New Name')
    end

    it 'prevents updating other users feeds' do
      other_user = create(:user)
      other_feed = create(:feed, user: other_user)

      put dashboard_feed_path(other_feed), params: {
        feed: { name: 'Hacked' }
      }

      expect(response).to have_http_status(404)
    end
  end

  describe 'DELETE /dashboard/feeds/:id' do
    it 'deletes the feed' do
      feed = create(:feed, user: user)
      expect {
        delete dashboard_feed_path(feed)
      }.to change(Feed, :count).by(-1)
    end

    it 'prevents deleting other users feeds' do
      other_user = create(:user)
      other_feed = create(:feed, user: other_user)

      delete dashboard_feed_path(other_feed)
      expect(response).to have_http_status(404)
    end
  end
end
