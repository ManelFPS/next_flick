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
hollywood_movies = [
  {
    title: "Inception",
    rating: 8.8,
    year: "2010",
    poster_url: "https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg",
    overview: "A skilled thief who steals corporate secrets through dream-sharing technology is given the inverse task of planting an idea into the mind of a CEO."
  },
  {
    title: "The Dark Knight",
    rating: 9.0,
    year: "2008",
    poster_url: "https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg",
    overview: "When the Joker wreaks havoc and chaos on the people of Gotham, Batman must accept one of the greatest psychological and physical tests of his ability to fight injustice."
  },
  {
    title: "Interstellar",
    rating: 8.7,
    year: "2014",
    poster_url: "https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg",
    overview: "A team of explorers travel through a wormhole in space in an attempt to ensure humanity's survival as Earth becomes uninhabitable."
  },
  {
    title: "Pulp Fiction",
    rating: 8.9,
    year: "1994",
    poster_url: "https://image.tmdb.org/t/p/w500/d5iIlFn5s0ImszYzBPb8JPIfbXD.jpg",
    overview: "The lives of two mob hitmen, a boxer, a gangster and his wife intertwine in four tales of violence and redemption in Los Angeles."
  },
  {
    title: "The Shawshank Redemption",
    rating: 9.3,
    year: "1994",
    poster_url: "https://image.tmdb.org/t/p/w500/9cqNxx0GxF0bflZmeSMuL5tnGzr.jpg",
    overview: "Over the course of several years, two convicts form a strong friendship, seeking consolation and eventual redemption through basic compassion."
  },
  {
    title: "Fight Club",
    rating: 8.8,
    year: "1999",
    poster_url: "https://image.tmdb.org/t/p/w500/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg",
    overview: "An insomniac office worker and a devil-may-care soap maker form an underground fight club that evolves into something much larger."
  },
  {
    title: "Forrest Gump",
    rating: 8.8,
    year: "1994",
    poster_url: "https://image.tmdb.org/t/p/w500/arw2vcBveWOVZr6pxd9XTd1TdQa.jpg",
    overview: "The history of the United States from the 1950s to the '70s unfolds from the perspective of an Alabama man with an extraordinary heart."
  },
  {
    title: "The Matrix",
    rating: 8.7,
    year: "1999",
    poster_url: "https://image.tmdb.org/t/p/w500/f89U3ADr1oiB1s9GkdPOEpXUk5H.jpg",
    overview: "A computer hacker learns from mysterious rebels about the true nature of his reality and his role in the war against its controllers."
  },
  {
    title: "Gladiator",
    rating: 8.5,
    year: "2000",
    poster_url: "https://image.tmdb.org/t/p/w500/ty8TGRuvJLPUmAR1H1nRIsgwvim.jpg",
    overview: "A former Roman General sets out to exact vengeance against the corrupt emperor who murdered his family and sent him into slavery."
  },
  {
    title: "Dune: Part Two",
    rating: 8.5,
    year: "2024",
    poster_url: "https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg",
    overview: "Paul Atreides unites with Chani and the Fremen while seeking revenge against the conspirators who destroyed his family."
  }
]

hollywood_movies.each do |attrs|
  movie = Movie.find_or_initialize_by(title: attrs[:title])
  movie.rating = attrs[:rating]
  movie.poster_url = attrs[:poster_url]
  movie.overview = attrs[:overview]
  movie.release_date = "#{attrs[:year]}-01-01" if Movie.column_names.include?("release_date")
  movie.release_year = attrs[:year].to_i if Movie.column_names.include?("release_year")
  movie.save!
end
