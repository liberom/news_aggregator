class Dashboard::HomeController < ApplicationController
  before_action :authenticate_user!

  def index
    @pagy, @articles = pagy(
      current_user.articles.recent,
      items: 12
    )
  end
end
