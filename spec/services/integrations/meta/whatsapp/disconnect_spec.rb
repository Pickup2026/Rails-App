require "rails_helper"

RSpec.describe Integrations::Meta::Whatsapp::Disconnect do
  subject(:service) { described_class.new(channel) }

  let(:channel) { instance_double("Tenant::WhatsappChannel", id: 1) }

  describe "#call" do
    before do
      allow(channel).to receive(:status=).with(:disconnected)
      allow(channel).to receive(:access_token=).with(nil)
      allow(channel).to receive(:disconnected_at=)
      allow(channel).to receive(:save).and_return(true)
    end

    it "sets status to disconnected" do
      expect(channel).to receive(:status=).with(:disconnected)
      service.call
    end

    it "clears access_token" do
      expect(channel).to receive(:access_token=).with(nil)
      service.call
    end

    it "sets disconnected_at to a Time" do
      expect(channel).to receive(:disconnected_at=).with(an_instance_of(ActiveSupport::TimeWithZone))
      service.call
    end

    it "returns true on save success" do
      expect(service.call).to eq(true)
    end

    context "when save fails" do
      before { allow(channel).to receive(:save).and_return(false) }

      it "returns false" do
        expect(service.call).to eq(false)
      end
    end
  end
end
