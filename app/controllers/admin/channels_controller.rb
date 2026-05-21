# frozen_string_literal: true

module Admin
  class ChannelsController < Admin::BaseController
    rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

    before_action :set_tenant
    before_action :set_whatsapp_channel, only: :destroy

    def create
      result = Integrations::Meta::Whatsapp::Connect.new(
        code: params[:code],
        phone_number_id: params[:phone_number_id],
        waba_id: params[:waba_id],
        tenant: @tenant
      ).call

      render turbo_stream: turbo_stream.replace(
        "whatsapp_channel_card",
        partial: "admin/tenants/whatsapp_channel_card",
        locals: { tenant: @tenant, channel: result.channel }
      )
    rescue Integrations::Meta::Whatsapp::Connect::Error
      render_channel_error("No pudimos conectar con Meta. Intentá de nuevo.")
    end

    def destroy
      if Integrations::Meta::Whatsapp::Disconnect.new(@whatsapp_channel).call
        render turbo_stream: turbo_stream.replace(
          "whatsapp_channel_card",
          partial: "admin/tenants/whatsapp_channel_card",
          locals: { tenant: @tenant, channel: nil }
        )
      else
        render_channel_error("No pudimos desconectar. Reintentá.")
      end
    end

    private

    def set_tenant
      @tenant = Core::Tenant.find(params[:tenant_id])
    end

    def set_whatsapp_channel
      @whatsapp_channel = @tenant.whatsapp_channels.connected.find(params[:id])
    end

    def render_channel_error(message)
      render turbo_stream: turbo_stream.replace(
        "whatsapp_channel_card",
        partial: "admin/tenants/whatsapp_channel_card",
        locals: { tenant: @tenant, channel: nil, error: message }
      ), status: :unprocessable_entity
    end
  end
end
