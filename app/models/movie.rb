# app/models/movie.rb
class Movie < ApplicationRecord
  GENRES = {
    28 => "Action", 12 => "Adventure", 16 => "Animation", 35 => "Comedy",
    80 => "Crime", 99 => "Documentary", 18 => "Drama", 10751 => "Family",
    14 => "Fantasy", 36 => "History", 27 => "Horror", 10402 => "Music",
    9648 => "Mystery", 10749 => "Romance", 878 => "Science Fiction",
    10770 => "TV Movie", 53 => "Thriller", 10752 => "War", 37 => "Western"
  }.freeze

  has_many :recommendations, dependent: :destroy
  has_many :lists, through: :recommendations

  validates :title, presence: true
  validates :tmdb_id, presence: true, uniqueness: true

  def genre_names
    genre_ids.filter_map { |id| GENRES[id] }
  end
end
