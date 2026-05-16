# frozen_string_literal: true

module Admin
  module Users
    class Create
      def initialize(user)
        @user = user
      end

      def call
        user.save
      end

      private

      attr_reader :user
    end
  end
end
