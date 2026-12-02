class RecommendationsController < ApplicationController
  def show
    @list = List.find(params[:list_id])
    @recommendation = @list.recommendations.find(params[:id])
    @movie = @recommendation.movie
  end

  def destroy
    @list = current_user.lists.find(params[:list_id])
    recommendation = @list.recommendations.find(params[:id])
    recommendation.destroy
    redirect_to list_path(@list), status: :see_other, notice: "Movie removed from list."
  end
end
