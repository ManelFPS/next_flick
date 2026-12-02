class RecommendationsController < ApplicationController
  def create
    list_id = params[:list_id] || params.dig(:recommendation, :list_id)
    movie_id = params[:movie_id] || params.dig(:recommendation, :movie_id)

    @list = current_user.lists.find(list_id)
    @movie = Movie.find(movie_id)
    @recommendation = Recommendation.find_or_initialize_by(list: @list, movie: @movie)

    if @recommendation.save
      redirect_to list_path(@list), notice: "#{@movie.title} added to #{@list.name}!"
    else
      redirect_back fallback_location: root_path, alert: "Could not add movie to list."
    end
  end

  def destroy
    @recommendation = Recommendation.find(params[:id])
    list = @recommendation.list
    @recommendation.destroy
    redirect_to list_path(list), status: :see_other
  end
end
