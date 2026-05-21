require "rails_helper"

RSpec.describe Admin::ChannelsController, type: :controller do
  let(:current_user) { instance_double("Core::User", id: 1, admin?: true) }
  let(:tenant) { instance_double("Core::Tenant", id: 5) }
  let(:channel) { instance_double("Tenant::WhatsappChannel", id: 9) }

  before do
    allow(controller).to receive(:current_user).and_return(current_user)
    allow(controller).to receive(:require_login)
    allow(Core::Tenant).to receive(:find).with("5").and_return(tenant)
  end

  describe "POST #create" do
    let(:connect_service) { instance_double("Integrations::Meta::Whatsapp::Connect") }
    let(:result) { instance_double("Integrations::Meta::Whatsapp::Connect::Result", channel: channel) }
    let(:params) { { tenant_id: "5", code: "FB-CODE", waba_id: "WABA-1", phone_number_id: "PN-1" } }

    before do
      allow(Integrations::Meta::Whatsapp::Connect).to receive(:new).with(
        code: "FB-CODE", phone_number_id: "PN-1", waba_id: "WABA-1", tenant: tenant
      ).and_return(connect_service)
    end

    context "when Connect succeeds" do
      before { allow(connect_service).to receive(:call).and_return(result) }

      it "returns 200 turbo stream" do
        post :create, params: params, as: :turbo_stream
        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      end
    end

    context "when Connect raises Error" do
      before do
        allow(connect_service).to receive(:call).and_raise(Integrations::Meta::Whatsapp::Connect::Error, "fail")
      end

      it "responds 422" do
        post :create, params: params, as: :turbo_stream
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "DELETE #destroy" do
    let(:disconnect_service) { instance_double("Integrations::Meta::Whatsapp::Disconnect") }

    before do
      channels_scope = double
      connected_scope = double
      allow(tenant).to receive(:whatsapp_channels).and_return(channels_scope)
      allow(channels_scope).to receive(:connected).and_return(connected_scope)
      allow(connected_scope).to receive(:find).with("9").and_return(channel)
      allow(Integrations::Meta::Whatsapp::Disconnect).to receive(:new).with(channel).and_return(disconnect_service)
    end

    context "when Disconnect succeeds" do
      before { allow(disconnect_service).to receive(:call).and_return(true) }

      it "returns 200 turbo stream" do
        delete :destroy, params: { tenant_id: "5", id: "9" }, as: :turbo_stream
        expect(response).to have_http_status(:ok)
      end
    end

    context "when channel is not found" do
      before do
        channels_scope = double
        connected_scope = double
        allow(tenant).to receive(:whatsapp_channels).and_return(channels_scope)
        allow(channels_scope).to receive(:connected).and_return(connected_scope)
        allow(connected_scope).to receive(:find).with("9").and_raise(ActiveRecord::RecordNotFound)
      end

      it "responds 404" do
        delete :destroy, params: { tenant_id: "5", id: "9" }, as: :turbo_stream
        expect(response).to have_http_status(:not_found)
      end
    end

    context "when Disconnect returns false" do
      before { allow(disconnect_service).to receive(:call).and_return(false) }

      it "responds 422" do
        delete :destroy, params: { tenant_id: "5", id: "9" }, as: :turbo_stream
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
