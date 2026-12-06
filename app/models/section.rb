class Section < ApplicationRecord
  has_many :indicators, dependent: :restrict_with_exception

  validates :slug, presence: true, uniqueness: true
  validates :name, presence: true
  validates :position, presence: true, numericality: { only_integer: true }
end
