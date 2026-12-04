class MoviesController < ApplicationController
  before_action :authenticate_user!

  def index
    @movies = Movie.limit(10)
    @lists = current_user.lists
  end

  def show
    @movie = Movie.find(params[:id])
    @lists = current_user.lists
  end
end
