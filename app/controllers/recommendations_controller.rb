class RecommendationsController < ApplicationController
  before_action :authenticate_user!

  def create
    @list = current_user.lists.find(params[:list_id])
    @movie = Movie.find(params[:movie_id])
    @recommendation = Recommendation.find_or_initialize_by(list: @list, movie: @movie)

    if @recommendation.respond_to?(:reason=) && @recommendation.reason.blank?
      @recommendation.reason = "Added from Featured Movies"
    end
    if @recommendation.respond_to?(:comment=) && @recommendation.comment.blank?
      @recommendation.comment = "Added from Featured Movies"
    end

    if @recommendation.save
      redirect_to list_path(@list), notice: "\"#{@movie.title}\" was added to #{@list.name}!", status: :see_other
    else
      redirect_to movies_path, alert: "Could not add movie: #{@recommendation.errors.full_messages.to_sentence}",
                               status: :see_other
    end
  end
end
