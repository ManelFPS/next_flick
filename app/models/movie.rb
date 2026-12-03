# app/models/movie.rb
class Movie < ApplicationRecord
  GENRES = {
    28 => "Action", 12 => "Adventure", 16 => "Animation", 35 => "Comedy",
    80 => "Crime", 99 => "Documentary", 18 => "Drama", 10_751 => "Family",
    14 => "Fantasy", 36 => "History", 27 => "Horror", 10_402 => "Music",
    9648 => "Mystery", 10_749 => "Romance", 878 => "Science Fiction",
    10_770 => "TV Movie", 53 => "Thriller", 10_752 => "War", 37 => "Western"
  }.freeze

  TITLE_SORT_SQL = "LOWER(REGEXP_REPLACE(movies.title, '^(the|an|a)[[:space:]]+', '', 'i'))".freeze
  scope :alphabetically, -> { order(Arel.sql(TITLE_SORT_SQL), :title, :id) }

  has_many :recommendations, dependent: :destroy
  has_many :lists, through: :recommendations

  validates :title, presence: true
  validates :tmdb_id, presence: true, uniqueness: true, allow_nil: true

  def genre_names
    genre_ids.filter_map { |id| GENRES[id] }
  end
end
