require "test_helper"

class LocaleAndTimeZoneTest < ActiveSupport::TestCase
  test "AC-1: default locale is pt-BR" do
    assert_equal :"pt-BR", I18n.default_locale
  end

  test "AC-5: time zone is Brasilia and converts UTC to -03:00" do
    assert_equal "Brasilia", Time.zone.name

    local = Time.utc(2026, 1, 15, 15, 0).in_time_zone
    assert_equal "12:00", local.strftime("%H:%M")
    assert_equal "-03:00", local.formatted_offset
  end
end
