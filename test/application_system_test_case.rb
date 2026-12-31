require "test_helper"

# Chrome 158+ rejects Capybara 3.40.0's Storage.clearDataForOrigin origin "*".
# Without this fallback, reset! raises and the next scenario keeps the previous session.
module ChromeResetWithoutWildcard
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    return unless params[:storageTypes].to_s.include?("local_storage")

    origin = Capybara.current_session.server.base_url
    super(cmd, { origin: origin, storageTypes: "local_storage" })
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcard)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    # Chrome 134+ can drop form-submit clicks unless this renderer feature is off.
    options.add_argument("--disable-features=DeferRendererTasksAfterInput")
  end
end
