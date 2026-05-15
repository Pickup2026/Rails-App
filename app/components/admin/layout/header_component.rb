module Admin
  module Layout
    class HeaderComponent < ViewComponent::Base
      def initialize(nav_badges:, current_user: nil)
        @nav_badges = nav_badges
        @current_user = current_user
      end

      private

      attr_reader :nav_badges, :current_user
    end
  end
end
