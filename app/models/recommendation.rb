class Recommendation < ApplicationRecord
  belongs_to :movie
  belongs_to :list

  validates :movie_id, uniqueness: { scope: :list_id }

  after_create :set_list_cover

  private

  def set_list_cover
    return if movie.poster_url.blank?

    list.with_lock("FOR NO KEY UPDATE") do
      list.update!(image_url: movie.poster_url) if list.image_url.blank?
    end
  end
end
