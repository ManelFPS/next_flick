class RecommendationsController < ApplicationController
<<<<<<< HEAD
  def destroy
    @recommendation = Recommendation.find(params[:id])
    @recommendation.destroy
    redirect_to list_path(@recommendation.list), status: :see_other
=======
  def show
    @list = List.find(params[:list_id])
    @recommendation = @list.recommendations.find(params[:id])
    @movie = @recommendation.movie
>>>>>>> 4c4ad6c82cb08cfe2caf661238d8b9767182b600
  end
end
