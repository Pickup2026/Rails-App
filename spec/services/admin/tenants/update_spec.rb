require "rails_helper"

RSpec.describe Admin::Tenants::Update do
  subject(:service) { described_class.new(tenant, attrs) }

  let(:tenant) { instance_double("Core::Tenant", id: 1) }
  let(:attrs)  { { "name" => "Acme", "tier" => "pro", "kalendar_enabled" => "1" } }

  describe "#call" do
    context "when update succeeds" do
      before { allow(tenant).to receive(:update).with(attrs).and_return(true) }

      it "calls #update with the attrs hash" do
        expect(tenant).to receive(:update).with(attrs).and_return(true)
        service.call
      end

      it "returns true" do
        expect(service.call).to eq(true)
      end
    end

    context "when update fails" do
      before { allow(tenant).to receive(:update).with(attrs).and_return(false) }

      it "returns false" do
        expect(service.call).to eq(false)
      end
    end
  end
end
