class MoviesController < ApplicationController
  def show
    @movie = Movie.find(params[:id])
    @chat = Chat.new
  end
end
