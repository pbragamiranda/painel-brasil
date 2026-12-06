class Source < ApplicationRecord
  has_many :indicators, dependent: :restrict_with_exception

  validates :slug, presence: true, uniqueness: true
  validates :name, :organization, presence: true
  validates :url, presence: true, format: { with: %r{\Ahttps://\S+\z}, message: :invalid }
end
