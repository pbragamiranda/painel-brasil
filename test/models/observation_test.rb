require "test_helper"

class ObservationTest < ActiveSupport::TestCase
  setup do
    section = Section.create!(slug: "macro", name: "Macro nacional", position: 1)
    source = Source.create!(slug: "bcb", name: "Banco Central do Brasil",
                            organization: "Banco Central do Brasil", url: "https://www.bcb.gov.br")
    @indicator = Indicator.create!(
      slug: "selic", name: "Taxa Selic (meta)", section: section, source: source,
      unit: "% a.a.", frequency: "diaria", monetary: false, territorial_levels: [ "pais" ]
    )
    @territory = Territory.create!(level: "pais", ibge_code: "1", name: "Brasil", slug: "brasil")
  end

  test "AC-1: duplicate indicator, territory, breakdown and period_start raises RecordNotUnique" do
    Observation.create!(indicator: @indicator, territory: @territory, breakdown: "total",
                        period_start: Date.new(2024, 1, 1), value: 1)

    assert_raises(ActiveRecord::RecordNotUnique) do
      Observation.create!(indicator: @indicator, territory: @territory, breakdown: "total",
                          period_start: Date.new(2024, 1, 1), value: 2)
    end
  end

  # covers: AC-1
  test "unique index holds even when validations are skipped (insert_all)" do
    Observation.create!(indicator: @indicator, territory: @territory, breakdown: "total",
                        period_start: Date.new(2024, 1, 1), value: 1)

    assert_raises(ActiveRecord::RecordNotUnique) do
      Observation.insert_all!([ { indicator_id: @indicator.id, territory_id: @territory.id,
                                 breakdown: "total", period_start: Date.new(2024, 1, 1), value: 2 } ])
    end
  end

  # covers: AC-1
  test "same key with a different breakdown saves" do
    Observation.create!(indicator: @indicator, territory: @territory, breakdown: "total",
                        period_start: Date.new(2024, 1, 1), value: 1)

    other = Observation.create!(indicator: @indicator, territory: @territory, breakdown: "cnae:C",
                                period_start: Date.new(2024, 1, 1), value: 2)
    assert other.persisted?
  end

  # covers: AC-1
  test "breakdown defaults to total" do
    obs = Observation.create!(indicator: @indicator, territory: @territory,
                              period_start: Date.new(2024, 2, 1), value: 1)
    assert_equal "total", obs.breakdown
    assert_equal "total", obs.reload.breakdown
  end

  test "AC-2: value round-trips with decimal(20,6) precision" do
    value = BigDecimal("12345678901234.123456")
    obs = Observation.create!(indicator: @indicator, territory: @territory,
                              period_start: Date.new(2024, 1, 1), value: value)

    assert_equal value, obs.reload.value
  end
end
