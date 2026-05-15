# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::Dashboard::RecentSubscriptionsTableComponent, type: :component do
  let(:rows) do
    [
      instance_double(
        "Admin::Dashboard::LoadMetrics::Subscription",
        customer_name: "Acme Inc",
        plan: "Pro",
        contact: "ana@acme.com",
        mrr: "$99",
        status: "active",
        avatar_initials: "AI",
        avatar_bg: "#dbeafe",
        rfc: "RFC-ACM-001",
        contact_name: "Ana Garcia"
      )
    ]
  end

  subject(:rendered) { render_inline(described_class.new(rows: rows)) }

  it "renders a row per subscription" do
    expect(rendered.css("tbody tr").length).to eq(1)
  end

  it "renders the customer name" do
    expect(rendered.to_html).to include("Acme Inc")
  end

  it "renders the plan" do
    expect(rendered.to_html).to include("Pro")
  end

  it "renders the status" do
    expect(rendered.to_html).to include("active")
  end

  context "when plan does not match known tiers" do
    let(:rows) do
      [
        instance_double(
          "Admin::Dashboard::LoadMetrics::Subscription",
          customer_name: "Acme Inc",
          plan: "Unknown",
          contact: "ana@acme.com",
          mrr: "$99",
          status: "active",
          avatar_initials: "AI",
          avatar_bg: "#dbeafe",
          rfc: "RFC-ACM-001",
          contact_name: "Ana Garcia"
        )
      ]
    end

    it "renders default plan badge class" do
      expect(rendered.to_html).to include("plan-badge--default")
    end
  end
end
