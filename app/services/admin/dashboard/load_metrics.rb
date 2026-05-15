# frozen_string_literal: true

module Admin
  module Dashboard
    class LoadMetrics
      Kpi            = Data.define(:label, :value, :delta_percent, :sparkline, :icon, :delta_text, :subtitle, :period_toggle, :chart_type)
      ProductRevenue = Data.define(:product, :percent, :amount, :color)
      Subscription   = Data.define(:customer_name, :plan, :contact, :mrr, :status, :avatar_initials, :avatar_bg, :rfc, :contact_name)
      NavBadges      = Data.define(:users, :customers, :payments)
      Result         = Data.define(:kpis, :revenue_by_product, :recent_subscriptions, :nav_badges)

      def call
        Result.new(
          kpis: build_kpis,
          revenue_by_product: build_revenue_by_product,
          recent_subscriptions: build_recent_subscriptions,
          nav_badges: build_nav_badges
        )
      end

      private

      def build_kpis
        [
          Kpi.new(
            label: "MRR",
            value: "$24,850",
            delta_percent: 12.5,
            sparkline: [ 22_200, 22_350, 22_500, 22_800, 23_100, 23_400, 23_800, 24_100, 24_350, 24_850 ],
            icon: "dollar-sign",
            delta_text: "+12.5%",
            subtitle: "+$2,762 vs. March · $298k ARR projected",
            period_toggle: true,
            chart_type: "area"
          ),
          Kpi.new(
            label: "Active customers",
            value: "1,248",
            delta_percent: 8.1,
            sparkline: [ 1150, 1160, 1180, 1195, 1205, 1218, 1225, 1235, 1240, 1248 ],
            icon: "users",
            delta_text: "+94 · this month",
            subtitle: nil,
            period_toggle: false,
            chart_type: "sparkline"
          ),
          Kpi.new(
            label: "New signups",
            value: "128",
            delta_percent: 18.0,
            sparkline: [ 95, 100, 105, 108, 110, 112, 115, 118, 122, 128 ],
            icon: "trending-up",
            delta_text: "+18% · vs. last month",
            subtitle: nil,
            period_toggle: false,
            chart_type: "sparkline"
          ),
          Kpi.new(
            label: "Churn rate",
            value: "2.4%",
            delta_percent: -0.6,
            sparkline: [ 3.2, 3.1, 3.0, 2.9, 2.8, 2.7, 2.6, 2.5, 2.45, 2.4 ],
            icon: "trending-down",
            delta_text: "-0.6% · improvement",
            subtitle: nil,
            period_toggle: false,
            chart_type: "sparkline"
          ),
          Kpi.new(
            label: "Avg revenue / user",
            value: "$19.91",
            delta_percent: 6.7,
            sparkline: [ 17.5, 17.8, 18.1, 18.3, 18.5, 18.8, 19.0, 19.2, 19.5, 19.91 ],
            icon: "dollar-sign",
            delta_text: "+$1.20 · per customer",
            subtitle: nil,
            period_toggle: false,
            chart_type: "sparkline"
          )
        ]
      end

      def build_revenue_by_product
        [
          ProductRevenue.new(product: :kathy, percent: 40, amount: "$9.7k", color: "#2563eb"),
          ProductRevenue.new(product: :karta, percent: 35, amount: "$8.9k", color: "#f97316"),
          ProductRevenue.new(product: :kalendar, percent: 25, amount: "$6.2k", color: "#06b6d4")
        ]
      end

      def build_recent_subscriptions
        [
          Subscription.new(
            customer_name: "Acme Corp",
            plan: "Pro",
            contact: "sofia@acme.io",
            mrr: "$75",
            status: "active",
            avatar_initials: "AC",
            avatar_bg: "#dbeafe",
            rfc: "RFC-ACM-001",
            contact_name: "Sofia Ramirez"
          ),
          Subscription.new(
            customer_name: "Lumen Studio",
            plan: "Starter",
            contact: "m.lee@lumen.co",
            mrr: "$30",
            status: "active",
            avatar_initials: "LS",
            avatar_bg: "#fce7f3",
            rfc: "RFC-LUM-002",
            contact_name: "Marcus Lee"
          ),
          Subscription.new(
            customer_name: "Northwind Retail",
            plan: "Enterprise",
            contact: "priva@nw.io",
            mrr: "$250",
            status: "active",
            avatar_initials: "NR",
            avatar_bg: "#f3e8ff",
            rfc: "RFC-NWR-003",
            contact_name: "Priva Patel"
          )
        ]
      end

      def build_nav_badges
        NavBadges.new(
          users: Core::User.count,
          customers: Core::Tenant.count,
          payments: 0
        )
      end
    end
  end
end
