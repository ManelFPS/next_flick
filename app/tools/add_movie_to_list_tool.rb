class AddMovieToListTool < RubyLLM::Tool
  description "Adds a TMDB-verified movie to the current user's movie list."

  parameter :tmdb_id, type: :integer, description: "The TMDB ID of a movie found using the movie search tool"

  MAX_ADDITIONS = 3

  def initialize(list:)
    @list = list
    @added_count = 0
  end

  def execute(tmdb_id:)
    return { error: "Invalid TMDB ID." } unless tmdb_id.is_a?(Integer) && tmdb_id.positive?

    add_movie(tmdb_id)
  rescue TmdbService::Error
    { error: "Could not retrieve the movie from TMDB." }
  rescue ActiveRecord::RecordInvalid => e
    { error: e.record.errors.full_messages.to_sentence }
  end

  private

  def add_movie(tmdb_id)
    movie = Movie.find_by(tmdb_id: tmdb_id)
    return movie_result(movie, "already_on_list") if movie && @list.movies.exists?(movie.id)
    return { error: "Maximum of #{MAX_ADDITIONS} movie additions reached." } if @added_count >= MAX_ADDITIONS

    movie = save_movie_to_list(movie, tmdb_id)
    @added_count += 1
    movie_result(movie, "added")
  end

  def save_movie_to_list(movie, tmdb_id)
    attributes = movie_attributes(TmdbService.new.movie_details(tmdb_id)) unless movie

    Movie.transaction(requires_new: true) do
      movie ||= Movie.find_or_create_by!(tmdb_id: tmdb_id) do |record|
        record.assign_attributes(attributes)
      end
      @list.recommendations.find_or_create_by!(movie: movie)
      movie
    end
  end

  def movie_attributes(data)
    {
      title: data["title"],
      rating: data["vote_average"],
      overview: data["overview"],
      poster_url: poster_url(data["poster_path"]),
      genre_ids: data["genres"].map { |genre| genre["id"] },
      release_date: data["release_date"]
    }
  end

  def poster_url(path)
    "https://image.tmdb.org/t/p/w500#{path}" if path.present?
  end

  def movie_result(movie, status)
    {
      status: status,
      tmdb_id: movie.tmdb_id,
      title: movie.title,
      release_date: movie.release_date,
      rating: movie.rating
    }
  end
end
