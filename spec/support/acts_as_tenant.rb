RSpec.configure do |config|
  config.after(:each) { ActsAsTenant.current_tenant = nil }
end
