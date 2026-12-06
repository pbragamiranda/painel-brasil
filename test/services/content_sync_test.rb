require "test_helper"
require "tmpdir"
require "fileutils"

class ContentSyncTest < ActiveSupport::TestCase
  FIXTURE_ROOT = Rails.root.join("test/fixtures/files/content")

  setup do
    @tmpdirs = []
  end

  teardown do
    @tmpdirs.each { |d| FileUtils.remove_entry(d) if File.exist?(d) }
  end

  # Copy of the fixture content that a test can edit freely.
  def tmp_content
    dir = Dir.mktmpdir("content_sync_test")
    @tmpdirs << dir
    FileUtils.cp_r("#{FIXTURE_ROOT}/.", dir)
    Pathname.new(dir)
  end

  def write_bad_indicator(root, changes)
    data = YAML.safe_load_file(root.join("indicadores/selic.yml")).merge("slug" => "ruim").merge(changes)
    File.write(root.join("indicadores/ruim.yml"), YAML.dump(data))
  end

  def counts
    [ Section.count, Source.count, Indicator.count ]
  end

  test "AC-5: repo content has the three sections in order" do
    ContentSync.call

    assert_equal 3, Section.count
    assert_equal [ [ "macro", "Macro nacional" ], [ "regional", "Regional" ], [ "fiscal", "Fiscal dos estados" ] ],
                 Section.order(:position).pluck(:slug, :name)
  end

  test "AC-6: repo content has the four official sources" do
    ContentSync.call

    assert_equal %w[bcb ibge pdet tesouro], Source.order(:slug).pluck(:slug)
    Source.find_each do |source|
      assert source.name.present?, "#{source.slug} name blank"
      assert source.organization.present?, "#{source.slug} organization blank"
      assert source.url.to_s.start_with?("https://"), "#{source.slug} url is #{source.url.inspect}"
    end
    assert_equal "Banco Central do Brasil", Source.find_by(slug: "bcb").organization
  end

  test "AC-7: selic fixture is synced with every attribute" do
    ContentSync.call(root: FIXTURE_ROOT)

    selic = Indicator.find_by!(slug: "selic")
    assert_equal "Taxa Selic (meta)", selic.name
    assert_equal "macro", selic.section.slug
    assert_equal "bcb", selic.source.slug
    assert_equal "% a.a.", selic.unit
    assert_equal "diaria", selic.frequency
    assert_equal false, selic.monetary
    assert_equal [ "pais" ], selic.territorial_levels
    assert_equal [ "juros", "inflacao" ], selic.event_tags
    assert_equal "Bcb::SgsImporter", selic.importer_class
    assert_equal({ "serie" => 432 }, selic.importer_config)
    assert_equal true, selic.published
    assert_equal File.read(FIXTURE_ROOT.join("indicadores/selic.md")), selic.body_md
  end

  test "AC-8: running twice keeps counts and ids" do
    root = tmp_content
    ContentSync.call(root: root)
    before_counts = counts
    ids = [ Section.order(:id).pluck(:id), Source.order(:id).pluck(:id), Indicator.order(:id).pluck(:id) ]

    ContentSync.call(root: root)

    assert_equal before_counts, counts
    assert_equal ids, [ Section.order(:id).pluck(:id), Source.order(:id).pluck(:id), Indicator.order(:id).pluck(:id) ]
  end

  # covers: AC-8
  test "changed nome updates the same record" do
    root = tmp_content
    ContentSync.call(root: root)
    id = Indicator.find_by!(slug: "selic").id

    path = root.join("indicadores/selic.yml")
    File.write(path, File.read(path).sub("Taxa Selic (meta)", "Selic meta"))
    ContentSync.call(root: root)

    selic = Indicator.find_by!(slug: "selic")
    assert_equal id, selic.id
    assert_equal "Selic meta", selic.name
  end

  # covers: AC-8
  test "last_imported_at survives a re-sync" do
    root = tmp_content
    ContentSync.call(root: root)
    stamp = Time.utc(2024, 5, 1, 12, 0, 0)
    Indicator.find_by!(slug: "selic").update_column(:last_imported_at, stamp)

    ContentSync.call(root: root)

    assert_equal stamp, Indicator.find_by!(slug: "selic").last_imported_at
  end

  {
    "unknown fonte" => [ { "fonte" => "xyz" }, "fonte" ],
    "frequencia not allowed" => [ { "frequencia" => "quinzenal" }, "frequencia" ],
    "slug differs from file name" => [ { "slug" => "outro" }, "slug" ]
  }.each do |label, (changes, key)|
    test "AC-9: invalid file (#{label}) fails naming file and key, DB unchanged" do
      root = tmp_content
      ContentSync.call(root: root)
      before_counts = counts

      # A valid change in the same run must be rolled back too.
      selic_path = root.join("indicadores/selic.yml")
      File.write(selic_path, File.read(selic_path).sub("Taxa Selic (meta)", "Nome novo"))
      write_bad_indicator(root, changes)

      error = assert_raises(ContentSync::InvalidContent) { ContentSync.call(root: root) }

      assert_includes error.message, "indicadores/ruim.yml"
      assert_includes error.message, key
      assert_equal before_counts, counts
      assert_equal "Taxa Selic (meta)", Indicator.find_by!(slug: "selic").name
      assert_nil Indicator.find_by(slug: "ruim")
    end
  end

  test "AC-10: removed indicator file unpublishes but keeps data" do
    root = tmp_content
    ContentSync.call(root: root)
    selic = Indicator.find_by!(slug: "selic")
    territory = Territory.create!(level: "pais", ibge_code: "1", name: "Brasil", slug: "brasil")
    Observation.create!(indicator: selic, territory: territory, period_start: Date.new(2024, 1, 1), value: 10.5)
    assert selic.published

    File.delete(root.join("indicadores/selic.yml"))
    File.delete(root.join("indicadores/selic.md"))
    section_ids = Section.order(:id).pluck(:id, :name)
    source_ids = Source.order(:id).pluck(:id, :name)

    ContentSync.call(root: root)

    selic.reload
    assert_equal false, selic.published
    assert_equal 1, selic.observations.count
    assert_equal section_ids, Section.order(:id).pluck(:id, :name)
    assert_equal source_ids, Source.order(:id).pluck(:id, :name)
  end
end
