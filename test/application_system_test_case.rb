require "test_helper"

# Capybara 3.40 (latest as of 2026-12) clears browser storage on reset with
# CDP Storage.clearDataForOrigin(origin: "*"). Chrome 158+ rejects the wildcard
# ("* is not a valid URL"), which errors every system test at teardown.
# When that happens, clear the app server's own origin instead, keeping isolation.
# Remove once Capybara ships a fix.
module ChromeWildcardStorageClearFix
  def execute_cdp(cmd, **params)
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    origin = Capybara.app_host || Capybara.current_session.server&.base_url
    super(cmd, **params, origin: origin) if origin
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeWildcardStorageClearFix)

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
