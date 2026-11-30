# frozen_string_literal: true

require 'capybara/rspec'
require 'selenium-webdriver'

Capybara.register_driver :headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument('--headless=new')
  options.add_argument('--window-size=1400,900')
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  # Keeps the console messages readable for JavascriptErrors.
  options.logging_prefs = { browser: 'ALL' }

  Capybara::Selenium::Driver.new(app, browser: :chrome, options:)
end

# Chrome 158 rejects the wildcard origin Capybara 3.40.0 passes to
# Storage.clearDataForOrigin in ChromeDriver#reset!, failing every system
# example on teardown with "invalid argument: * is not a valid URL".
# Clear all cookies and the app server's local storage instead.
# Remove once Capybara ships a fix:
# https://github.com/teamcapybara/capybara/issues/2865
module ClearStorageWithoutWildcardOrigin
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

    super('Network.clearBrowserCookies')
    return unless params[:storageTypes].to_s.include?('local_storage')

    base_url = Capybara.current_session.server&.base_url
    super(cmd, origin: base_url, storageTypes: 'local_storage') if base_url
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ClearStorageWithoutWildcardOrigin)

RSpec.configure do |config|
  config.before(:each, type: :system) { driven_by :headless_chrome }
end
