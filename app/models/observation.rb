class Observation < ApplicationRecord
  STATUSES = %w[final preliminar revisado].freeze

  belongs_to :indicator
  belongs_to :territory

  # No uniqueness validation: the unique index on
  # (indicator_id, territory_id, breakdown, period_start) is the guard, and importers upsert on it.
  validates :period_start, presence: true
  validates :breakdown, presence: true
  validates :status, inclusion: { in: STATUSES }
end
