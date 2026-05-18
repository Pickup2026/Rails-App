# frozen_string_literal: true

module Admin
  module WhatsappChannels
    class Connect
      def initialize(channel)
        @channel = channel
      end

      def call
        channel.status = :connected
        channel.connected_at = Time.current
        channel.save
      end

      private

      attr_reader :channel
    end
  end
end
