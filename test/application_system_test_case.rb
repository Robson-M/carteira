require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  # Os campos das listas não têm <label> visível, só aria-label.
  Capybara.enable_aria_label = true
end

# Chrome recente recusa `Storage.clearDataForOrigin` com origin "*", que o
# Capybara 3.40 usa ao resetar a sessão entre testes. Nesse caso limpamos só
# os cookies. Remover quando o Capybara corrigir.
module ChromeStorageResetFix
  def execute_cdp(cmd, params = {})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == "Storage.clearDataForOrigin"

    browser.manage.delete_all_cookies
  end
end
require "capybara/selenium/driver"
require "capybara/selenium/driver_specializations/chrome_driver"
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetFix)
