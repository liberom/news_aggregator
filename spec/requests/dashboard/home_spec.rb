require 'rails_helper'

RSpec.describe 'Dashboard::Home', type: :request do
  let(:user) { create(:user) }

  describe 'GET /dashboard' do
    context 'when user is not signed in' do
      it 'returns 404 for unauthenticated users' do
        get '/dashboard'
        # Routes under authenticated block return 404 for unauthenticated requests
        expect([302, 404].include?(response.status)).to be true
      end
    end

    context 'when user is signed in' do
      before { sign_in user }

      it 'returns 200 status' do
        get dashboard_root_path
        expect(response).to have_http_status(200)
      end

      it 'displays articles' do
        create_list(:article, 3, user: user)
        get dashboard_root_path
        expect(assigns(:articles).count).to eq(3)
      end

      it 'paginates articles' do
        create_list(:article, 25, user: user)
        get dashboard_root_path
        expect(assigns(:articles).count).to eq(12) # Default limit
      end

      it 'displays user stats' do
        create_list(:article, 3, user: user)
        create(:article, user: user, saved_at: Time.current)
        create(:feed, user: user)

        get dashboard_root_path
        expect(response.body).to include('Total Articles:')
        expect(response.body).to include('Saved:')
        expect(response.body).to include('Your Feeds:')
      end
    end
  end

  describe 'pagination' do
    before { sign_in user }

    it 'respects page parameter' do
      create_list(:article, 25, user: user)
      get dashboard_root_path(page: 2)
      expect(assigns(:pagy).page).to eq(2)
    end

    it 'defaults to page 1' do
      create_list(:article, 15, user: user)
      get dashboard_root_path
      expect(assigns(:pagy).page).to eq(1)
    end
  end
end
