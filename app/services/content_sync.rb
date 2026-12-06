# Loads editorial content (ADR 0005) from YAML/Markdown files into the DB:
#
#   content/secoes.yml            -> Section
#   content/fontes/<slug>.yml     -> Source
#   content/indicadores/<slug>.yml (+ <slug>.md) -> Indicator
#
# All-or-nothing: the first invalid file raises InvalidContent (naming the file
# and the YAML key) and rolls back every change of the run. Records are matched
# by slug, so ids are stable across runs. Indicators whose file is gone are
# unpublished, never deleted; sections and sources are never deleted.
class ContentSync
  class InvalidContent < StandardError; end

  Result = Data.define(:sections, :sources, :indicators, :unpublished)

  SECTION_KEYS = {
    "slug" => :slug, "nome" => :name, "descricao" => :description, "posicao" => :position
  }.freeze

  SOURCE_KEYS = {
    "slug" => :slug, "nome" => :name, "organizacao" => :organization, "url" => :url,
    "licenca" => :license, "notas" => :notes
  }.freeze

  INDICATOR_KEYS = {
    "slug" => :slug, "nome" => :name, "nome_curto" => :short_name,
    "secao" => :section, "fonte" => :source,
    "unidade" => :unit, "rotulo_unidade" => :unit_label, "casas_decimais" => :decimals,
    "frequencia" => :frequency, "monetario" => :monetary, "niveis" => :territorial_levels,
    "maior_melhor" => :higher_is_better, "linhas_referencia" => :reference_lines,
    "desagregacoes" => :breakdowns, "eventos_tags" => :event_tags,
    "importer" => :importer_class, "importer_config" => :importer_config,
    "resumo" => :summary, "publicado" => :published
  }.freeze

  # Values used when an optional key is absent or empty (other optional keys become nil).
  INDICATOR_DEFAULTS = { decimals: 2, event_tags: [], published: false }.freeze

  BOOLEAN_KEYS = %w[monetario maior_melhor publicado].freeze
  REQUIRED_BOOLEAN_KEYS = %w[monetario].freeze
  LIST_KEYS = %w[niveis eventos_tags].freeze

  def self.call(root: Rails.root.join("content"))
    new(root).call
  end

  def initialize(root)
    @root = Pathname.new(root)
  end

  def call
    check_root!

    ApplicationRecord.transaction(requires_new: true) do
      sections = sync_sections
      sources = sync_sources
      indicator_slugs = sync_indicators
      unpublished = unpublish_missing(indicator_slugs)

      Result.new(sections: sections, sources: sources, indicators: indicator_slugs.size, unpublished: unpublished)
    end
  end

  private
    attr_reader :root

    # A missing root (typo in the path, content/ not deployed) would otherwise
    # look like "no indicators" and unpublish every one of them.
    def check_root!
      invalid!(root.join("secoes.yml"), nil, :missing_file, root: root.to_s) unless root.join("secoes.yml").file?
    end

    def sync_sections
      path = root.join("secoes.yml")
      entries = load_yaml(path)
      invalid!(path, nil, :not_a_list) unless entries.is_a?(Array)

      seen = []
      entries.each do |data|
        invalid!(path, nil, :not_a_hash) unless data.is_a?(Hash)
        invalid!(path, "slug", :duplicate_slug, slug: data["slug"]) if seen.include?(data["slug"])
        seen << data["slug"]

        section = Section.find_or_initialize_by(slug: data["slug"].to_s)
        section.assign_attributes(mapped(data, SECTION_KEYS))
        save!(section, path, SECTION_KEYS)
      end
      entries.size
    end

    def sync_sources
      files("fontes").each do |path|
        data = load_hash(path)
        check_slug!(path, data)

        source = Source.find_or_initialize_by(slug: data["slug"])
        source.assign_attributes(mapped(data, SOURCE_KEYS))
        save!(source, path, SOURCE_KEYS)
      end.size
    end

    def sync_indicators
      files("indicadores").map do |path|
        data = load_hash(path)
        check_slug!(path, data)
        check_types!(path, data)

        indicator = Indicator.find_or_initialize_by(slug: data["slug"])
        indicator.assign_attributes(indicator_attributes(path, data))
        save!(indicator, path, INDICATOR_KEYS)
        indicator.slug
      end
    end

    def unpublish_missing(synced_slugs)
      Indicator.where.not(slug: synced_slugs).where(published: true)
               .update_all(published: false, updated_at: Time.current)
    end

    def indicator_attributes(path, data)
      attributes = mapped(data, INDICATOR_KEYS.except("secao", "fonte"))
      INDICATOR_DEFAULTS.each { |column, default| attributes[column] = default if attributes[column].nil? }
      attributes[:short_name] = data["nome"] if data["nome_curto"].nil?
      attributes[:section] = find_reference!(Section, path, data, "secao")
      attributes[:source] = find_reference!(Source, path, data, "fonte")

      md = path.sub_ext(".md")
      attributes[:body_md] = md.file? ? md.read : nil
      attributes
    end

    # Every mapped column is written on each run, so a key removed from the file resets the column.
    def mapped(data, keys)
      keys.to_h { |key, column| [ column, data[key] ] }
    end

    def find_reference!(model, path, data, key)
      model.find_by(slug: data[key].to_s) || invalid!(path, key, :unknown_reference, value: data[key])
    end

    def check_slug!(path, data)
      expected = path.basename(".yml").to_s
      invalid!(path, "slug", :slug_mismatch, slug: data["slug"], expected: expected) unless data["slug"] == expected
    end

    def check_types!(path, data)
      REQUIRED_BOOLEAN_KEYS.each { |key| invalid!(path, key, :blank) if data[key].nil? }
      BOOLEAN_KEYS.each do |key|
        invalid!(path, key, :not_boolean) unless data[key].nil? || [ true, false ].include?(data[key])
      end
      LIST_KEYS.each do |key|
        invalid!(path, key, :not_a_list) unless data[key].nil? || data[key].is_a?(Array)
      end
    end

    def save!(record, path, keys)
      return if record.save

      error = record.errors.first
      invalid!(path, key_for(keys, error.attribute), :model_error, message: error.message)
    end

    def key_for(keys, column)
      keys.key(column) || column.to_s
    end

    def files(folder)
      root.glob("#{folder}/*.yml").sort
    end

    def load_hash(path)
      data = load_yaml(path)
      invalid!(path, nil, :not_a_hash) unless data.is_a?(Hash)
      data
    end

    def load_yaml(path)
      YAML.safe_load_file(path)
    rescue Psych::Exception => e
      invalid!(path, nil, :syntax, message: e.message)
    end

    def invalid!(path, key, reason, **details)
      file = path.relative_path_from(root).to_s
      detail = I18n.t("content_sync.errors.#{reason}", **details)
      raise InvalidContent, [ file, key, detail ].compact.join(": ")
    end
end
