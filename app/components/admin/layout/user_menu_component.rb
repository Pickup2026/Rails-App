module Admin
  module Layout
    class UserMenuComponent < ViewComponent::Base
      def initialize(user:)
        @user = user
      end

      private

      attr_reader :user

      def initials
        name = display_name
        name.split(/[\s._-]+/).first(2).map { |w| w[0].upcase }.join
      end

      def display_name
        user.email.split("@").first
      end
    end
  end
end
