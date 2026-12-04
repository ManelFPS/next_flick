class RecommendationsController < ApplicationController
  def new
    @list = current_user.lists.find(params[:list_id])
    @movie = Movie.new
  end

  def show
    @list = current_user.lists.find(params[:list_id])
    @recommendation = @list.recommendations.find(params[:id])
    @movie = @recommendation.movie
  end

  def create # rubocop:disable Metrics/MethodLength
    @list = current_user.lists.find(params[:list_id])
    @movie = Movie.new(movie_params)

    if @movie.save
      @recommendation = Recommendation.new(
        list: @list,
        movie: @movie
      )

      if @recommendation.save
        redirect_to list_path(@list)
      else
        render :new, status: :unprocessable_entity
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @list = current_user.lists.find(params[:list_id])
    recommendation = @list.recommendations.find(params[:id])
    recommendation.destroy
    redirect_to list_path(@list), status: :see_other, notice: "Movie removed from list."
  end

  private

  def movie_params
    params.require(:movie).permit(:title, :rating, :overview, :poster_url, :release_date)
  end
end
