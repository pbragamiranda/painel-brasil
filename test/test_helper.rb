ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"

# No real HTTP from tests, ever: stub external APIs with fixtures in test/fixtures/files/.
# Allowed: the app itself (localhost) and the remote browser of the dev container.
WebMock.disable_net_connect!(allow_localhost: true, allow: [ ENV["SELENIUM_HOST"] ].compact)

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
