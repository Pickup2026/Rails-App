# frozen_string_literal: true

module Admin
  module Tenants
    class Update
      def initialize(tenant, attrs)
        @tenant = tenant
        @attrs = attrs
      end

      def call
        tenant.update(attrs)
      end

      private

      attr_reader :tenant, :attrs
    end
  end
end
