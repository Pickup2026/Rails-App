require "rails_helper"

RSpec.describe Authentication::Login do
  subject(:service) { described_class.new(email, password) }

  let(:email) { "user@example.com" }
  let(:password) { "password123" }
  let(:user) { instance_double("Core::User") }

  describe "#call" do
    context "when credentials are valid" do
      before do
        allow(Core::User).to receive(:authenticate).with(email, password).and_return(user)
      end

      it "returns the authenticated user" do
        expect(service.call).to eq(user)
      end
    end

    context "when credentials are invalid" do
      before do
        allow(Core::User).to receive(:authenticate).with(email, password).and_return(nil)
      end

      it "returns nil" do
        expect(service.call).to be_nil
      end
    end
  end
end
