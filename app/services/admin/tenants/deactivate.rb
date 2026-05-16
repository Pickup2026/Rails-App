# frozen_string_literal: true

module Admin
  module Tenants
    class Deactivate
      def initialize(tenant)
        @tenant = tenant
      end

      def call
        return false if tenant.inactive?

        tenant.inactive!
        true
      end

      private

      attr_reader :tenant
    end
  end
end
