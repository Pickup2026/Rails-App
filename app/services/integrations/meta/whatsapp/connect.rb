# frozen_string_literal: true

module Integrations
  module Meta
    module Whatsapp
      class Connect
        include HTTParty
        base_uri "https://graph.facebook.com"

        Result = Data.define(:channel)
        Error = Class.new(StandardError)

        FACEBOOK_API_VERSION = "v21.0"

        def initialize(code:, phone_number_id:, waba_id:, tenant:)
          @code = code
          @phone_number_id = phone_number_id
          @waba_id = waba_id
          @tenant = tenant
        end

        def call
          access_token = fetch_access_token
          phone_number = fetch_phone_number(access_token)

          channel = tenant.whatsapp_channels.find_or_initialize_by(waba_id: waba_id)
          channel.assign_attributes(
            phone_number_id: phone_number_id,
            phone_number: phone_number,
            access_token: access_token,
            status: :connected,
            connected_at: Time.current
          )

          raise Error, "No se pudo guardar el canal" unless channel.save

          Result.new(channel: channel)
        end

        private

        attr_reader :code, :phone_number_id, :waba_id, :tenant

        def fetch_access_token
          response = self.class.get(
            "/#{FACEBOOK_API_VERSION}/oauth/access_token",
            query: {
              client_id: Rails.application.credentials.dig(:facebook, :app_id),
              client_secret: Rails.application.credentials.dig(:facebook, :app_secret),
              code: code
            }
          )

          unless response.success?
            message = response.parsed_response.dig("error", "message") ||
                      "token exchange failed (HTTP #{response.code})"
            raise Error, message
          end

          access_token = response.parsed_response["access_token"]
          raise Error, "missing access_token in response" if access_token.blank?

          access_token
        end

        def fetch_phone_number(access_token)
          response = self.class.get(
            "/#{FACEBOOK_API_VERSION}/#{phone_number_id}",
            headers: { "Authorization" => "Bearer #{access_token}" }
          )

          return "" unless response.success?

          response.parsed_response["display_phone_number"].to_s
        end
      end
    end
  end
end
