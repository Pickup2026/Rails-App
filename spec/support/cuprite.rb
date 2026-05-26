require 'capybara/cuprite'

Capybara.register_driver(:cuprite) do |app|
  Capybara::Cuprite::Driver.new(app, window_size: [ 1200, 800 ], headless: true, process_timeout: 30)
end

Capybara.javascript_driver = :cuprite
Capybara.default_driver     = :rack_test

RSpec.configure do |config|
  config.before(:each, type: :system) do |example|
    driven_by(example.metadata[:js] ? :cuprite : :rack_test)
  end
end
