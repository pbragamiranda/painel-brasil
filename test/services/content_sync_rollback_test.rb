require "test_helper"
require "tmpdir"
require "fileutils"

# Robustness tests for ContentSync that complement the locked AC tests in
# content_sync_test.rb.
class ContentSyncRollbackTest < ActiveSupport::TestCase
  FIXTURE_ROOT = Rails.root.join("test/fixtures/files/content")

  setup do
    @dir = Dir.mktmpdir("content_sync_rollback_test")
    FileUtils.cp_r("#{FIXTURE_ROOT}/.", @dir)
    @root = Pathname.new(@dir)
    ContentSync.call(root: @root)
  end

  teardown do
    FileUtils.remove_entry(@dir) if File.exist?(@dir)
  end

  def edit(relative, from, to)
    path = @root.join(relative)
    File.write(path, File.read(path).sub(from, to))
  end

  def write_indicator(slug, changes = {})
    data = YAML.safe_load_file(@root.join("indicadores/selic.yml")).merge("slug" => slug).merge(changes)
    File.write(@root.join("indicadores/#{slug}.yml"), YAML.dump(data))
  end

  # covers: AC-9
  test "changes saved before the invalid file are rolled back" do
    edit("secoes.yml", "Macro nacional", "Seção nova")
    edit("fontes/bcb.yml", "nome: Banco Central do Brasil", "nome: Fonte nova")
    edit("indicadores/selic.yml", "Taxa Selic (meta)", "Nome novo")
    write_indicator("aaa-nova")
    # Sorts after selic.yml, so every valid change above is saved first.
    write_indicator("zzz-ruim", "frequencia" => "quinzenal")

    error = assert_raises(ContentSync::InvalidContent) { ContentSync.call(root: @root) }

    assert_includes error.message, "indicadores/zzz-ruim.yml: frequencia"
    assert_equal "Macro nacional", Section.find_by!(slug: "macro").name
    assert_equal "Banco Central do Brasil", Source.find_by!(slug: "bcb").name
    assert_equal "Taxa Selic (meta)", Indicator.find_by!(slug: "selic").name
    assert_nil Indicator.find_by(slug: "aaa-nova")
    assert_nil Indicator.find_by(slug: "zzz-ruim")
  end

  test "empty defaulted keys fall back to their defaults" do
    write_indicator("vazio", "eventos_tags" => nil, "casas_decimais" => nil, "publicado" => nil)

    ContentSync.call(root: @root)

    indicator = Indicator.find_by!(slug: "vazio")
    assert_equal [], indicator.event_tags
    assert_equal 2, indicator.decimals
    assert_equal false, indicator.published
  end

  test "a missing content root fails and keeps indicators published" do
    missing = @root.join("nao-existe")

    error = assert_raises(ContentSync::InvalidContent) { ContentSync.call(root: missing) }

    assert_includes error.message, "secoes.yml"
    assert Indicator.find_by!(slug: "selic").published
  end
end
