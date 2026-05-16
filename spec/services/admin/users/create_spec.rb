require "rails_helper"

RSpec.describe Admin::Users::Create do
  subject(:service) { described_class.new(user) }

  let(:user) { instance_double("Core::User", id: 1) }

  describe "#call" do
    context "when user saves successfully" do
      before { allow(user).to receive(:save).and_return(true) }

      it "calls #save on the user" do
        expect(user).to receive(:save).and_return(true)
        service.call
      end

      it "returns true" do
        expect(service.call).to be(true)
      end
    end

    context "when user fails to save" do
      before { allow(user).to receive(:save).and_return(false) }

      it "returns false" do
        expect(service.call).to be(false)
      end
    end
  end
end
