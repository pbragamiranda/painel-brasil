require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  if ENV["SELENIUM_HOST"]
    # Dev container: Chrome runs in the `selenium` service and reaches the app server over the compose network.
    driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ], options: {
      browser: :remote, url: "http://#{ENV.fetch("SELENIUM_HOST")}:4444"
    }

    setup do
      Capybara.server_host = "0.0.0.0"
      Capybara.app_host = "http://#{IPSocket.getaddress(Socket.gethostname)}:#{Capybara.server_port}"
    end
  else
    driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1000 ]
  end
end
