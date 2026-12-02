class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:home]

  def home
    @movies = Movie.order(rating: :desc).limit(12)
    @lists = user_signed_in? ? current_user.lists : []
  end
end
