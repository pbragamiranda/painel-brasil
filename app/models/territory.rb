class Territory < ApplicationRecord
  LEVELS = %w[pais regiao uf municipio].freeze

  # IBGE code length per level (mirrors the territories_ibge_code_format_check constraint).
  IBGE_CODE_FORMATS = {
    "pais" => /\A\d\z/,
    "regiao" => /\A\d\z/,
    "uf" => /\A\d{2}\z/,
    "municipio" => /\A\d{7}\z/
  }.freeze

  belongs_to :parent, class_name: "Territory", optional: true
  has_many :children, class_name: "Territory", foreign_key: :parent_id,
                      inverse_of: :parent, dependent: :restrict_with_exception
  has_many :observations, dependent: :restrict_with_exception

  validates :name, :slug, :ibge_code, presence: true
  validates :level, inclusion: { in: LEVELS }
  validates :ibge_code, uniqueness: { scope: :level }
  validates :slug, uniqueness: { scope: :level }
  validate :ibge_code_matches_level

  private
    def ibge_code_matches_level
      format = IBGE_CODE_FORMATS[level]
      return if format.nil? || ibge_code.blank?

      errors.add(:ibge_code, :invalid) unless format.match?(ibge_code)
    end
end
