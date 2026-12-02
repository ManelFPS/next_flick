# db/seeds.rb
require "json"
require "open-uri"

abort "Don't run these seeds in production!" if Rails.env.production?

puts "Cleaning the database..."
Message.destroy_all
Chat.destroy_all
Recommendation.destroy_all
List.destroy_all
Movie.destroy_all
User.destroy_all

base_url = "https://tmdb.lewagon.com/movie/top_rated"
image_url = "https://image.tmdb.org/t/p/w500"
target = 100
page = 1

puts "Fetching top rated movies from TMDB..."
while Movie.count < target && page <= 20
  response = URI.open("#{base_url}?page=#{page}").read
  results = JSON.parse(response)["results"]

  results.each do |movie|
    break if Movie.count >= target
    next if movie["overview"].blank?

    Movie.find_or_create_by!(tmdb_id: movie["id"]) do |new_movie|
      new_movie.title        = movie["title"]
      new_movie.overview     = movie["overview"]
      new_movie.genre_ids    = movie["genre_ids"]
      new_movie.release_date = movie["release_date"].presence
      new_movie.rating       = movie["vote_average"]
      new_movie.poster_url   = movie["poster_path"] ? "#{image_url}#{movie["poster_path"]}" : nil
    end
  end

  page += 1
end
puts "#{Movie.count} movies created."

puts "Creating test user and lists..."
user = User.create!(email: "test@example.com", password: "password")
user.lists.create!(name: "My first list")

hulk_list = user.lists.create!(
  name: "Hulk",
  image_url: "#{image_url}/gKzYx79y0AQTL4UAk1cBQJ3nvrm.jpg"
)

sample_movies = [
  {
    tmdb_id: 1724,
    title: "The Incredible Hulk",
    overview: "Bruce Banner searches for a cure to his gamma radiation poisoning while on the run.",
    rating: 6.7,
    poster_url: "#{image_url}/gKzYx79y0AQTL4UAk1cBQJ3nvrm.jpg"
  },
  {
    tmdb_id: 24428,
    title: "The Avengers",
    overview: "Earth's mightiest heroes unite.",
    rating: 8.0,
    poster_url: "#{image_url}/RYMX2wcKCBAr24UyPD7xwmjaTn.jpg"
  },
  {
    tmdb_id: 284053,
    title: "Thor: Ragnarok",
    overview: "Thor must escape Sakaar to save Asgard.",
    rating: 7.9,
    poster_url: "#{image_url}/rzRwTcFvttcN1ZpX2xv4j3tSdJu.jpg"
  },
  {
    tmdb_id: 299534,
    title: "Avengers: Endgame",
    overview: "The Avengers assemble once more.",
    rating: 8.4,
    poster_url: "#{image_url}/or06FN3Dka5tukK1e9sl16pB3iy.jpg"
  }
]

sample_movies.each do |attrs|
  movie = Movie.find_or_create_by!(tmdb_id: attrs[:tmdb_id]) do |new_movie|
    new_movie.title      = attrs[:title]
    new_movie.overview   = attrs[:overview]
    new_movie.rating     = attrs[:rating]
    new_movie.poster_url = attrs[:poster_url]
  end
  Recommendation.find_or_create_by!(list: hulk_list, movie: movie)
end

puts "Test user ready: test@example.com / password"
puts "Done!"
