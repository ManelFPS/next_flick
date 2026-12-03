require "net/http"
require "json"

class TmdbService
  BASE_URL = "https://api.themoviedb.org/3".freeze

  class Error < StandardError; end

  def search_movies(query)
    response = get("/search/movie", { query: query, include_adult: false, language: "en-US" })
    response["results"]
  end

  def movie_details(tmdb_id)
    get("/movie/#{Integer(tmdb_id)}", { language: "en-US" })
  end

  private

  def get(path, params = {})
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params)
    response = perform_request(uri)

    raise Error, "TMDB request failed: HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  rescue Net::OpenTimeout, Net::ReadTimeout, SocketError,
         Errno::ECONNREFUSED, JSON::ParserError => e
    raise Error, "TMDB request failed: #{e.class}"
  end

  def build_request(uri)
    request = Net::HTTP::Get.new(uri)
    request["Authorization"] = "Bearer #{ENV.fetch('TMDB_API_TOKEN')}"
    request["Accept"] = "application/json"
    request
  end

  def perform_request(uri)
    Net::HTTP.start(
      uri.hostname,
      uri.port,
      use_ssl: true,
      open_timeout: 5,
      read_timeout: 10
    ) do |http|
      http.request(build_request(uri))
    end
  end
end
