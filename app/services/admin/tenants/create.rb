# frozen_string_literal: true

module Admin
  module Tenants
    class Create
      def initialize(tenant)
        @tenant = tenant
      end

      def call
        tenant.identifier ||= tenant.slug
        tenant.save
      end

      private

      attr_reader :tenant
    end
  end
end
