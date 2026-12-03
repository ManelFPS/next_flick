class GetListMoviesTool < RubyLLM::Tool
  description "Searches, filters, sorts and counts movies on the current user's list. Does not modify the list."

  parameter :title, description: "Full or partial movie title", required: false
  parameter :genre, description: "TMDB genre name, such as Horror or Science Fiction", required: false
  parameter :from_year, type: :integer, description: "Earliest release year, inclusive", required: false
  parameter :to_year, type: :integer, description: "Latest release year, inclusive", required: false
  parameter :min_rating, type: :number, description: "Minimum rating from 0 to 10", required: false
  parameter :max_rating, type: :number, description: "Maximum rating from 0 to 10", required: false
  parameter :sort_by, description: "title_asc, title_desc, rating_asc, rating_desc, release_asc, release_desc, added_asc or added_desc", required: false
  parameter :limit, type: :integer, description: "Number of results to return, from 1 to 50. Default: 20", required: false
  parameter :offset, type: :integer, description: "Number of matching results to skip. Default: 0", required: false

  DEFAULT_LIMIT = 20
  MAX_RESULTS = 50

  SORT_ORDERS = {
    "title_asc" => "movies.title ASC",
    "title_desc" => "movies.title DESC",
    "rating_asc" => "movies.rating ASC NULLS LAST",
    "rating_desc" => "movies.rating DESC NULLS LAST",
    "release_asc" => "movies.release_date ASC NULLS LAST",
    "release_desc" => "movies.release_date DESC NULLS LAST",
    "added_asc" => "recommendations.created_at ASC",
    "added_desc" => "recommendations.created_at DESC"
  }.freeze

  class InvalidFilter < StandardError; end

  def initialize(list:)
    @list = list
  end

  def execute(**filters)
    scope = filtered_recommendations(filters)
    build_result(scope, filters)
  rescue InvalidFilter => e
    { error: e.message }
  end

  private

  def filtered_recommendations(filters)
    scope = Recommendation.where(list_id: @list.id).joins(:movie)
    scope = filter_title(scope, filters[:title])
    scope = filter_genre(scope, filters[:genre])
    scope = filter_years(scope, filters[:from_year], filters[:to_year])
    filter_ratings(scope, filters[:min_rating], filters[:max_rating])
  end

  def filter_title(scope, title)
    return scope if title.blank?

    query = Movie.sanitize_sql_like(title.strip)
    scope.where("movies.title ILIKE ?", "%#{query}%")
  end

  def filter_genre(scope, genre)
    return scope if genre.blank?

    genre_id = Movie::GENRES.find { |_, name| name.casecmp?(genre.strip) }&.first
    raise InvalidFilter, "Unknown genre: #{genre}." unless genre_id

    scope.where("? = ANY(movies.genre_ids)", genre_id)
  end

  def filter_years(scope, from_year, to_year)
    validate_bounds(from_year, to_year, 1..9999, Integer)
    return scope if from_year.nil? && to_year.nil?

    start_date = Date.new(from_year, 1, 1) if from_year
    end_date = Date.new(to_year, 12, 31) if to_year
    scope.where(movies: { release_date: start_date..end_date })
  end

  def filter_ratings(scope, min_rating, max_rating)
    validate_bounds(min_rating, max_rating, 0..10, Numeric)
    return scope if min_rating.nil? && max_rating.nil?

    scope.where(movies: { rating: min_rating..max_rating })
  end

  def validate_bounds(minimum, maximum, range, type)
    values = [minimum, maximum].compact
    unless values.all? { |value| value.is_a?(type) && range.cover?(value) }
      raise InvalidFilter, "Filter values must be within #{range}."
    end

    return unless minimum && maximum && minimum > maximum

    raise InvalidFilter, "Minimum value cannot exceed maximum value."
  end

  def build_result(scope, filters)
    limit = filters[:limit] || DEFAULT_LIMIT
    offset = filters[:offset] || 0
    validate_pagination(limit, offset)

    results = sorted_recommendations(scope, filters[:sort_by]).offset(offset).limit(limit).preload(:movie)

    { total_matches: scope.count,
      offset: offset,
      returned_count: results.size,
      movies: results.map { |recommendation| movie_result(recommendation) } }
  end

  def validate_pagination(limit, offset)
    unless limit.is_a?(Integer) && limit.between?(1, MAX_RESULTS)
      raise InvalidFilter, "Limit must be between 1 and #{MAX_RESULTS}."
    end

    return if offset.is_a?(Integer) && offset >= 0

    raise InvalidFilter, "Offset must be a non-negative integer."
  end

  def sorted_recommendations(scope, sort_by)
    order = SORT_ORDERS[sort_by || "added_desc"]
    raise InvalidFilter, "Invalid sorting option." unless order

    scope.order(Arel.sql(order), Arel.sql("movies.id ASC"))
  end

  def movie_result(recommendation)
    movie = recommendation.movie
    { movie_id: movie.id, tmdb_id: movie.tmdb_id, title: movie.title, rating: movie.rating,
      release_date: movie.release_date, genres: movie.genre_names,
      overview: movie.overview&.truncate(300), added_at: recommendation.created_at }
  end
end
