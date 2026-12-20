require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  # Chrome 159 rejects the wildcard URL Capybara sends when it resets the
  # session. The scenario has already finished by then.
  def after_teardown
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    nil
  end
end
