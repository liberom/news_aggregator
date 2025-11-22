class Dashboard::PreferencesController < ApplicationController
  before_action :authenticate_user!

  def show
    @preferences = current_user.feed_preference
  end

  def update
    @preferences = current_user.feed_preference
    if @preferences.update(preferences_params)
      redirect_to dashboard_preferences_path, notice: 'Preferences updated'
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def preferences_params
    params.require(:feed_preference).permit(
      :include_left, :include_center, :include_right,
      categories: [], countries: []
    )
  end
end
