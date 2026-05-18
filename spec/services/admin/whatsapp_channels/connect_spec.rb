require "rails_helper"

RSpec.describe Admin::WhatsappChannels::Connect do
  subject(:service) { described_class.new(channel) }

  let(:channel) { instance_double("Tenant::WhatsappChannel", id: 1) }

  describe "#call" do
    context "when channel saves" do
      before do
        allow(channel).to receive(:status=).with(:connected)
        allow(channel).to receive(:connected_at=)
        allow(channel).to receive(:save).and_return(true)
      end

      it "sets status to connected" do
        expect(channel).to receive(:status=).with(:connected)
        service.call
      end

      it "sets connected_at to a Time" do
        expect(channel).to receive(:connected_at=).with(an_instance_of(ActiveSupport::TimeWithZone))
        service.call
      end

      it "returns true" do
        expect(service.call).to eq(true)
      end
    end

    context "when save fails" do
      before do
        allow(channel).to receive(:status=)
        allow(channel).to receive(:connected_at=)
        allow(channel).to receive(:save).and_return(false)
      end

      it "returns false" do
        expect(service.call).to eq(false)
      end
    end
  end
end
