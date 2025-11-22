class FeedsController < ApplicationController
  def index
    @feeds = Feed.where(user: current_user) if user_signed_in?
  end

  def show
    @feed = Feed.find(params[:id])
    authorize_feed!(@feed)

    respond_to do |format|
      format.html do
        @pagy, @articles = pagy(@feed.articles, items: 15)
      end
      format.rss do
        render :show, layout: false
      end
    end
  end

  private

  def authorize_feed!(feed)
    redirect_to root_path, alert: 'Not authorized' unless feed.user == current_user || feed.user.nil?
  end
end
