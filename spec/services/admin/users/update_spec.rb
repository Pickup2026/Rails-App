require "rails_helper"

RSpec.describe Admin::Users::Update do
  subject(:service) { described_class.new(user, attrs) }

  let(:user)  { instance_double("Core::User", id: 1) }
  let(:attrs) { { first_name: "Ada", last_name: "Lovelace", email: "ada@kodim.tech" } }

  describe "#call" do
    context "when update succeeds" do
      before { allow(user).to receive(:update).with(attrs).and_return(true) }

      it "calls #update with permitted attrs" do
        expect(user).to receive(:update).with(attrs).and_return(true)
        service.call
      end

      it "returns true" do
        expect(service.call).to be(true)
      end
    end

    context "when update fails" do
      before { allow(user).to receive(:update).with(attrs).and_return(false) }

      it "returns false" do
        expect(service.call).to be(false)
      end
    end
  end
end
