class SearchMoviesTool < RubyLLM::Tool
  description "Searches TMDB for movies by title and returns verified movie information."

  parameter :query, description: "The title of the movie to search for"

  MAX_RESULTS = 5

  def execute(query:)
    return { error: "A movie title is required." } if query.blank?

    movies = TmdbService.new.search_movies(query)

    movies.first(MAX_RESULTS).map do |movie|
      movie.slice("id", "title", "release_date", "overview", "vote_average")
    end
  rescue TmdbService::Error
    { error: "TMDB is temporarily unavailable." }
  end
end
