# frozen_string_literal: true

module Admin
  module Users
    class Update
      def initialize(user, attrs)
        @user = user
        @attrs = attrs
      end

      def call
        user.update(attrs)
      end

      private

      attr_reader :user, :attrs
    end
  end
end
