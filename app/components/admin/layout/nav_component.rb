module Admin
  module Layout
    class NavComponent < ViewComponent::Base
      NAV_ITEMS = [
        { key: "dashboard", label: "Dashboard", path: :admin_dashboard_index_path, kbd: "D" },
        { key: "users",     label: "Users",     path: nil,                          kbd: "U" },
        { key: "customers", label: "Customers", path: nil,                          kbd: "C" },
        { key: "payments",  label: "Payments",  path: nil,                          kbd: "P" }
      ].freeze

      def initialize(nav_badges:)
        @nav_badges = nav_badges
      end

      private

      attr_reader :nav_badges

      def path_for(item)
        return "#" if item[:path].nil?
        helpers.public_send(item[:path])
      end

      def active?(key)
        helpers.controller_path == "admin/dashboard" && key == "dashboard"
      end
    end
  end
end
