module Admin
  module Layout
    class NavComponent < ViewComponent::Base
      NAV_ITEMS = [
        { key: "dashboard", label: "Dashboard", path: :admin_dashboard_index_path, kbd: "D" },
        { key: "users",     label: "Users",     path: :admin_users_path,             kbd: "U" },
        { key: "customers", label: "Customers", path: :admin_tenants_path,           kbd: "C" },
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
        case key
        when "dashboard" then helpers.controller_path == "admin/dashboard"
        when "users"     then helpers.controller_path == "admin/users"
        when "customers" then helpers.controller_path == "admin/tenants"
        else false
        end
      end
    end
  end
end
