class RemoveMovieFromListTool < RubyLLM::Tool
  description "Removes a movie from the current user's list without deleting it from the movie catalogue."

  parameter :movie_id, type: :integer, description: "The local database movie ID, not the TMDB ID"

  MAX_REMOVALS = 3

  def initialize(list:)
    @list = list
    @removed_count = 0
  end

  def execute(movie_id:)
    return { error: "Invalid movie ID." } unless movie_id.is_a?(Integer) && movie_id.positive?

    remove_movie(movie_id)
  rescue ActiveRecord::RecordNotDestroyed
    { error: "Could not remove the movie from the list." }
  end

  private

  def remove_movie(movie_id)
    recommendation = @list.recommendations.find_by(movie_id: movie_id)
    return { status: "not_on_list", movie_id: movie_id } unless recommendation
    return { error: "Maximum of #{MAX_REMOVALS} movie removals reached." } if @removed_count >= MAX_REMOVALS

    movie = recommendation.movie
    recommendation.destroy!
    @removed_count += 1
    movie_result(movie)
  end

  def movie_result(movie)
    {
      status: "removed",
      movie_id: movie.id,
      tmdb_id: movie.tmdb_id,
      title: movie.title,
      release_date: movie.release_date
    }
  end
end
