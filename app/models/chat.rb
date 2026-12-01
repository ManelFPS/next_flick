class Chat < ApplicationRecord
  belongs_to :user
  belongs_to :list
  has_many :messages, dependent: :destroy

  validates :list_id, uniqueness: true
end
