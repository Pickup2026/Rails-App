require "rails_helper"

RSpec.describe Admin::Tenants::Deactivate do
  subject(:service) { described_class.new(tenant) }

  let(:tenant) { instance_double("Core::Tenant", id: 1) }

  describe "#call" do
    context "when tenant is already inactive" do
      before { allow(tenant).to receive(:inactive?).and_return(true) }

      it "returns false without calling #inactive!" do
        expect(tenant).not_to receive(:inactive!)
        expect(service.call).to eq(false)
      end
    end

    context "when tenant is active" do
      before do
        allow(tenant).to receive(:inactive?).and_return(false)
        allow(tenant).to receive(:inactive!).and_return(true)
      end

      it "calls #inactive! on the tenant" do
        expect(tenant).to receive(:inactive!).and_return(true)
        service.call
      end

      it "returns true" do
        expect(service.call).to eq(true)
      end
    end
  end
end
