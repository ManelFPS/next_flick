class List < ApplicationRecord
  belongs_to :user
  has_many :recommendations, dependent: :destroy
  has_many :movies, through: :recommendations
  has_one :chat, dependent: :destroy

  validates :name, presence: true
end
