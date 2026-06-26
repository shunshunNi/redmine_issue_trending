# frozen_string_literal: true

require 'capybara'
require 'playwright'
require 'playwright/test'

module PlaywrightBrowser
  class << self
    attr_reader :browser

    def start!
      cli = ENV.fetch('PLAYWRIGHT_CLI_EXECUTABLE_PATH') do
        Rails.root.join('node_modules/.bin/playwright').to_s
      end
      @fiber = Fiber.new do
        Playwright.create(playwright_cli_executable_path: cli) do |playwright|
          playwright.chromium.launch(headless: ENV.fetch('HEADLESS', '1') != '0') do |browser|
            Fiber.yield(browser)
          end
        end
      end
      @browser = @fiber.resume
    end

    def stop!
      @fiber.resume
    end
  end
end

class CapybaraNullDriver < Capybara::Driver::Base
  def needs_server?
    true
  end
end

Capybara.register_driver(:null) { CapybaraNullDriver.new }

RSpec.configure do |config|
  config.include Playwright::Test::Matchers, driver: :null

  config.before(:suite) { PlaywrightBrowser.start! }
  config.after(:suite)  { PlaywrightBrowser.stop! }

  config.around(driver: :null) do |example|
    Capybara.current_driver = :null
    base_url = Capybara.current_session.server.base_url
    PlaywrightBrowser.browser.new_context(baseURL: base_url) do |context|
      @playwright_page = context.new_page
      example.run
    end
    Capybara.reset_sessions!
    Capybara.use_default_driver
  end
end
