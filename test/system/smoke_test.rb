require "application_system_test_case"

# Proves the browser stack works end to end (app server ↔ Chrome). Replace once real pages exist.
class SmokeTest < ApplicationSystemTestCase
  test "health check page renders in a real browser" do
    visit rails_health_check_path
    assert_selector "body"
  end
end
