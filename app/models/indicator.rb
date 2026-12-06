class Indicator < ApplicationRecord
  FREQUENCIES = %w[diaria semanal mensal trimestral anual].freeze

  belongs_to :section
  belongs_to :source
  has_many :observations, dependent: :restrict_with_exception

  validates :slug, presence: true, uniqueness: true
  validates :name, :unit, presence: true
  validates :frequency, inclusion: { in: FREQUENCIES }
  validates :monetary, inclusion: { in: [ true, false ] }
  validates :published, inclusion: { in: [ true, false ] }
  validates :decimals, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :territorial_levels_subset

  private
    def territorial_levels_subset
      levels = Array(territorial_levels)
      if levels.empty? || (levels - Territory::LEVELS).any?
        errors.add(:territorial_levels, :inclusion)
      end
    end
end
