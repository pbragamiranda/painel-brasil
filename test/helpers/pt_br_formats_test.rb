require "test_helper"

class PtBrFormatsTest < ActionView::TestCase
  test "AC-2: number helpers use pt-BR delimiters and separators" do
    assert_equal "1.234.567", number_with_delimiter(1234567)
    assert_equal "1.234,5", number_with_precision(1234.5, precision: 1)
    assert_equal "10,5%", number_to_percentage(10.5, precision: 1)
  end

  test "AC-3: currency is formatted in R$" do
    assert_equal "R$ 1.234,56", number_to_currency(1234.56)
  end

  test "AC-4: dates are localized in pt-BR" do
    assert_equal "05/03/2026", I18n.l(Date.new(2026, 3, 5))
    assert_equal "05 de março de 2026", I18n.l(Date.new(2026, 3, 5), format: :long)
    assert_equal "mar/2026", I18n.l(Date.new(2026, 3, 1), format: "%b/%Y")
  end
end
