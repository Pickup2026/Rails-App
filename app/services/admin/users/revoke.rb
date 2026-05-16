# frozen_string_literal: true

module Admin
  module Users
    class Revoke
      def initialize(user)
        @user = user
      end

      def call
        user.customer!
        true
      end

      private

      attr_reader :user
    end
  end
end
