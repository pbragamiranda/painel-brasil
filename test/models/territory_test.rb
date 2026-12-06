require "test_helper"

class TerritoryTest < ActiveSupport::TestCase
  def build(level:, ibge_code:, slug: "t-#{level}-#{ibge_code}")
    Territory.new(level: level, ibge_code: ibge_code, name: "Território", slug: slug)
  end

  test "AC-3: municipio needs a 7-digit ibge_code" do
    assert_not build(level: "municipio", ibge_code: "330455").valid?
    assert_not build(level: "municipio", ibge_code: "33045570").valid?
    assert build(level: "municipio", ibge_code: "3304557").valid?
  end

  # covers: AC-3
  test "uf needs a 2-digit ibge_code" do
    assert build(level: "uf", ibge_code: "33").valid?
    assert_not build(level: "uf", ibge_code: "3304557").valid?
  end

  # covers: AC-3
  test "level outside pais, regiao, uf, municipio is invalid" do
    assert_not build(level: "estado", ibge_code: "33").valid?
  end

  test "AC-4: same code can exist in different levels" do
    regiao = build(level: "regiao", ibge_code: "1", slug: "norte")
    pais = build(level: "pais", ibge_code: "1", slug: "brasil")

    assert regiao.save
    assert pais.save
  end

  # covers: AC-4
  test "duplicate municipio ibge_code is invalid" do
    Territory.create!(level: "municipio", ibge_code: "3304557", name: "Rio de Janeiro", slug: "rio-de-janeiro")
    dup = build(level: "municipio", ibge_code: "3304557", slug: "outro-slug")

    assert_not dup.valid?
  end

  # covers: AC-4
  test "unique index on (level, ibge_code) rejects duplicates when validations are skipped" do
    Territory.create!(level: "municipio", ibge_code: "3304557", name: "Rio de Janeiro", slug: "rio-de-janeiro")
    dup = build(level: "municipio", ibge_code: "3304557", slug: "outro-slug")

    assert_raises(ActiveRecord::RecordNotUnique) { dup.save(validate: false) }
  end
end
