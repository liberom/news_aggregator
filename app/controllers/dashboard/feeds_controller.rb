class Dashboard::FeedsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_feed, only: [:show, :edit, :update, :destroy]

    def index
      @feeds = current_user.feeds
    end

    def show
      @pagy, @articles = pagy(@feed.articles, items: 15)
    end

    def new
      @feed = Feed.new
    end

    def create
      @feed = current_user.feeds.build(feed_params)

      if @feed.save
        redirect_to dashboard_feeds_path, notice: 'Feed created successfully'
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @feed.update(feed_params)
        redirect_to dashboard_feeds_path, notice: 'Feed updated successfully'
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @feed.destroy
      redirect_to dashboard_feeds_path, notice: 'Feed deleted'
    end

    def default_feed
      @feed = current_user.feeds.find_by(is_default: true) || current_user.feeds.first
      redirect_to dashboard_feed_path(@feed) if @feed
    end

    private

    def set_feed
      @feed = current_user.feeds.find(params[:id])
    end

    def feed_params
      params.require(:feed).permit(
        :name, :query, :category, :country,
        :include_left, :include_center, :include_right, :is_default
      )
    end
  end
