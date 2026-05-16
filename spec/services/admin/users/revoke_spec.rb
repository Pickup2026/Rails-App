require "rails_helper"

RSpec.describe Admin::Users::Revoke do
  subject(:service) { described_class.new(user) }

  let(:user) { instance_double("Core::User", id: 2) }

  describe "#call" do
    it "downgrades the user scope to customer via #customer!" do
      expect(user).to receive(:customer!).and_return(true)
      service.call
    end

    it "returns true on success" do
      allow(user).to receive(:customer!).and_return(true)
      expect(service.call).to be(true)
    end
  end
end
