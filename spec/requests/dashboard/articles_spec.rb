require 'rails_helper'

RSpec.describe 'Dashboard::Articles', type: :request do
  let(:user) { create(:user) }
  let(:article) { create(:article, user: user) }

  before { sign_in user }

  describe 'GET /dashboard/articles' do
    it 'returns articles for the signed-in user' do
      create_list(:article, 3, user: user)
      get dashboard_articles_path, params: { format: 'html' }
      expect(response).to have_http_status(200)
      expect(assigns(:articles).count).to eq(3)
    end

    it 'does not show other users articles' do
      other_user = create(:user)
      create_list(:article, 2, user: user)
      create_list(:article, 2, user: other_user)

      get dashboard_articles_path, params: { format: 'html' }
      expect(assigns(:articles).count).to eq(2)
    end
  end

  describe 'GET /dashboard/articles/:id' do
    it 'shows article details' do
      get dashboard_article_path(article), params: { format: 'html' }
      expect(response).to have_http_status(200)
      expect(assigns(:article)).to eq(article)
    end

    it 'returns 404 for other users articles' do
      other_user = create(:user)
      other_article = create(:article, user: other_user)
      get dashboard_article_path(other_article), params: { format: 'html' }
      expect(response).to have_http_status(404)
    end
  end

  describe 'POST /dashboard/articles/:id/save' do
    it 'saves an article' do
      expect(article.saved_at).to be_nil
      post save_dashboard_article_path(article)
      expect(article.reload.saved_at).to be_present
    end

    it 'redirects with success message' do
      post save_dashboard_article_path(article)
      expect(response).to redirect_to(dashboard_articles_path)
    end

    it 'prevents saving other users articles' do
      other_user = create(:user)
      other_article = create(:article, user: other_user)

      post save_dashboard_article_path(other_article)
      expect(response).to have_http_status(404)
    end
  end

  describe 'DELETE /dashboard/articles/:id/unsave' do
    let(:saved_article) { create(:article, user: user, saved_at: Time.current) }

    it 'unsaves an article' do
      expect(saved_article.saved_at).to be_present
      delete unsave_dashboard_article_path(saved_article)
      expect(saved_article.reload.saved_at).to be_nil
    end

    it 'redirects with success message' do
      delete unsave_dashboard_article_path(saved_article)
      expect(response).to redirect_to(dashboard_articles_path)
    end

    it 'prevents unsaving other users articles' do
      other_user = create(:user)
      other_article = create(:article, user: other_user, saved_at: Time.current)

      delete unsave_dashboard_article_path(other_article)
      expect(response).to have_http_status(404)
    end
  end

  describe 'filtering' do
    before do
      @left_article = create(:article, user: user, political_leaning: :left)
      @center_article = create(:article, user: user, political_leaning: :center)
      @right_article = create(:article, user: user, political_leaning: :right)
    end

    it 'filters by political leaning' do
      get dashboard_articles_path, params: { filters: { political_leaning: 'left' }, format: 'html' }
      expect(assigns(:articles)).to include(@left_article)
      expect(assigns(:articles)).not_to include(@center_article)
    end
  end
end
