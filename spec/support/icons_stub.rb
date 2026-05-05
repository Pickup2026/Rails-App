RSpec.configure do |config|
  config.before(:each, type: :component) do
    allow_any_instance_of(Icons::Icon).to receive(:svg).and_return('<svg aria-hidden="true"></svg>')
  end
end
