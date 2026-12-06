require "application_system_test_case"

# Proves the browser stack works end to end (app server ↔ Chrome) on the home page.
class SmokeTest < ApplicationSystemTestCase
  test "home page renders in a real browser" do
    visit root_path
    assert_selector "h1", text: "Painel Brasil"
  end
end
