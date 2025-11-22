class Dashboard::ArticlesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_article, only: [:show, :save, :unsave]

  def index
    @pagy, @articles = pagy(
      current_user.articles.recent,
      items: 15
    )

    filter_articles if params[:filters].present?
  end

  def show
  end

  def save
    @article.update(saved_at: Time.current)
    redirect_to dashboard_articles_path, notice: 'Article saved'
  end

  def unsave
    @article.update(saved_at: nil)
    redirect_to dashboard_articles_path, notice: 'Article removed from saved'
  end

  private

  def set_article
    @article = current_user.articles.find(params[:id])
  end

  def filter_articles
    filters = params[:filters]
    articles = current_user.articles

    if filters[:political_leaning].present?
      articles = articles.by_political_leaning(filters[:political_leaning])
    end

    if filters[:country].present?
      articles = articles.by_country(filters[:country])
    end

    if filters[:category].present?
      articles = articles.by_category(filters[:category])
    end

    @pagy, @articles = pagy(articles.recent, items: 15)
  end
end
