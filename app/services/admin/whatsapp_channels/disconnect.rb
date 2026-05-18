# frozen_string_literal: true

module Admin
  module WhatsappChannels
    class Disconnect
      def initialize(channel)
        @channel = channel
      end

      def call
        channel.status = :disconnected
        channel.access_token = nil
        channel.disconnected_at = Time.current
        channel.save
      end

      private

      attr_reader :channel
    end
  end
end
