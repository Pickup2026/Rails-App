require "webmock"

WebMock.enable!
WebMock.disable_net_connect!(
  allow_localhost: true,
  allow_chunked_responses: true
)

RSpec.configure do |config|
  config.include WebMock::API
  config.before(:each) { WebMock.reset! }
end
