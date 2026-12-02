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

puts "Creating test user..."
user = User.create!(email: "test@example.com", password: "password")
list = user.lists.create!(name: "My first list")
puts "Test user ready: test@example.com / password"

puts "Adding a movie to the test list..."
list.recommendations.create!(movie: Movie.first)

puts "Done!"
