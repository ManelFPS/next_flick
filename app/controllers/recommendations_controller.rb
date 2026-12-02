class RecommendationsController < ApplicationController
  def show
    @list = List.find(params[:list_id])
    @recommendation = @list.recommendations.find(params[:id])
    @movie = @recommendation.movie
  end
end
