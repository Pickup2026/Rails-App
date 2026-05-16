require "rails_helper"

RSpec.describe Admin::Tenants::Create do
  subject(:service) { described_class.new(tenant) }

  let(:tenant) { instance_double("Core::Tenant", id: 1, slug: "acme", identifier: nil) }

  describe "#call" do
    context "when identifier is blank" do
      before do
        allow(tenant).to receive(:identifier).and_return(nil)
        allow(tenant).to receive(:identifier=).with("acme")
        allow(tenant).to receive(:save).and_return(true)
      end

      it "backfills identifier from slug" do
        expect(tenant).to receive(:identifier=).with("acme")
        service.call
      end

      it "returns true" do
        expect(service.call).to eq(true)
      end
    end

    context "when identifier is already set" do
      before do
        allow(tenant).to receive(:identifier).and_return("preset")
        allow(tenant).to receive(:save).and_return(true)
      end

      it "does not overwrite identifier" do
        expect(tenant).not_to receive(:identifier=)
        service.call
      end
    end

    context "when save fails" do
      before do
        allow(tenant).to receive(:identifier).and_return("preset")
        allow(tenant).to receive(:save).and_return(false)
      end

      it "returns false" do
        expect(service.call).to eq(false)
      end
    end
  end
end
