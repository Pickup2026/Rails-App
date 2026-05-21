require "rails_helper"

RSpec.describe Integrations::Meta::Whatsapp::Connect do
  subject(:service) do
    described_class.new(code: "FB-CODE", phone_number_id: "PN-123", waba_id: "WABA-1", tenant: tenant)
  end

  let(:tenant) { instance_double("Core::Tenant") }
  let(:channel) { instance_double("Tenant::WhatsappChannel") }
  let(:channels) { double }

  before do
    allow(Rails.application.credentials).to receive(:dig).with(:facebook, :app_id).and_return("APP_ID")
    allow(Rails.application.credentials).to receive(:dig).with(:facebook, :app_secret).and_return("APP_SECRET")
    allow(tenant).to receive(:whatsapp_channels).and_return(channels)
    allow(channels).to receive(:find_or_initialize_by).with(waba_id: "WABA-1").and_return(channel)
  end

  describe "#call" do
    context "when Meta returns token + phone and channel saves" do
      before do
        stub_request(:get, "https://graph.facebook.com/v21.0/oauth/access_token?client_id=APP_ID&client_secret=APP_SECRET&code=FB-CODE")
          .to_return(status: 200, body: { access_token: "EAAGm0PX-test" }.to_json, headers: { "Content-Type" => "application/json" })
        stub_request(:get, "https://graph.facebook.com/v21.0/PN-123")
          .with(headers: { "Authorization" => "Bearer EAAGm0PX-test" })
          .to_return(status: 200, body: { display_phone_number: "+593 99 999 0000" }.to_json, headers: { "Content-Type" => "application/json" })
        allow(channel).to receive(:assign_attributes)
        allow(channel).to receive(:save).and_return(true)
      end

      it "assigns attributes and returns Result with channel" do
        expect(channel).to receive(:assign_attributes).with(
          phone_number_id: "PN-123",
          phone_number: "+593 99 999 0000",
          access_token: "EAAGm0PX-test",
          status: :connected,
          connected_at: an_instance_of(ActiveSupport::TimeWithZone)
        )

        result = service.call

        expect(result.channel).to eq(channel)
      end
    end

    context "when Meta phone number lookup fails" do
      before do
        stub_request(:get, "https://graph.facebook.com/v21.0/oauth/access_token?client_id=APP_ID&client_secret=APP_SECRET&code=FB-CODE")
          .to_return(status: 200, body: { access_token: "EAAGm0PX-test" }.to_json, headers: { "Content-Type" => "application/json" })
        stub_request(:get, "https://graph.facebook.com/v21.0/PN-123")
          .with(headers: { "Authorization" => "Bearer EAAGm0PX-test" })
          .to_return(status: 500, body: {}.to_json, headers: { "Content-Type" => "application/json" })
        allow(channel).to receive(:assign_attributes)
        allow(channel).to receive(:save).and_return(true)
      end

      it "assigns empty phone_number and returns Result with channel" do
        expect(channel).to receive(:assign_attributes).with(
          phone_number_id: "PN-123",
          phone_number: "",
          access_token: "EAAGm0PX-test",
          status: :connected,
          connected_at: an_instance_of(ActiveSupport::TimeWithZone)
        )

        result = service.call

        expect(result.channel).to eq(channel)
      end
    end

    context "when Meta returns 400 on token exchange" do
      before do
        stub_request(:get, "https://graph.facebook.com/v21.0/oauth/access_token?client_id=APP_ID&client_secret=APP_SECRET&code=FB-CODE")
          .to_return(status: 400, body: { error: { message: "invalid code" } }.to_json, headers: { "Content-Type" => "application/json" })
      end

      it "raises Connect::Error" do
        expect { service.call }.to raise_error(described_class::Error, /invalid code/)
      end
    end

    context "when Meta returns 200 but no access_token" do
      before do
        stub_request(:get, "https://graph.facebook.com/v21.0/oauth/access_token?client_id=APP_ID&client_secret=APP_SECRET&code=FB-CODE")
          .to_return(status: 200, body: { foo: "bar" }.to_json, headers: { "Content-Type" => "application/json" })
      end

      it "raises Connect::Error" do
        expect { service.call }.to raise_error(described_class::Error, /missing access_token/)
      end
    end

    context "when channel.save returns false" do
      before do
        stub_request(:get, "https://graph.facebook.com/v21.0/oauth/access_token?client_id=APP_ID&client_secret=APP_SECRET&code=FB-CODE")
          .to_return(status: 200, body: { access_token: "EAAGm0PX-test" }.to_json, headers: { "Content-Type" => "application/json" })
        stub_request(:get, "https://graph.facebook.com/v21.0/PN-123")
          .to_return(status: 200, body: { display_phone_number: "+593 99 999 0000" }.to_json, headers: { "Content-Type" => "application/json" })
        allow(channel).to receive(:assign_attributes)
        allow(channel).to receive(:save).and_return(false)
      end

      it "raises Connect::Error" do
        expect { service.call }.to raise_error(described_class::Error, /guardar/)
      end
    end
  end
end
