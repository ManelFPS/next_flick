class RecommendationsController < ApplicationController
  def destroy
    @recommendation = Recommendation.find(params[:id])
    @recommendation.destroy
    redirect_to list_path(@recommendation.list), status: :see_other
  end
end
