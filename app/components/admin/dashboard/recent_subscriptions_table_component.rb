module Admin
  module Dashboard
    class RecentSubscriptionsTableComponent < ViewComponent::Base
      def initialize(rows:)
        @rows = rows
      end

      private

      attr_reader :rows

      def plan_badge_class(plan)
        case plan.downcase
        when "pro"
          "plan-badge--pro"
        when "starter"
          "plan-badge--starter"
        when "enterprise"
          "plan-badge--enterprise"
        else
          "plan-badge--default"
        end
      end
    end
  end
end
