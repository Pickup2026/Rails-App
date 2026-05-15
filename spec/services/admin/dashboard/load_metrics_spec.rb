# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::Dashboard::LoadMetrics do
  subject(:service) { described_class.new }

  before do
    allow(Core::User).to receive(:count).and_return(7)
    allow(Core::Tenant).to receive(:count).and_return(3)
  end

  describe "#call" do
    let(:result) { service.call }

    it "returns kpis with exactly five entries in fixed order" do
      labels = result.kpis.map(&:label)
      expect(labels).to eq([
        "MRR",
        "Active customers",
        "New signups",
        "Churn rate",
        "Avg revenue / user"
      ])
    end

    it "returns revenue_by_product for kathy, karta, kalendar in that order" do
      products = result.revenue_by_product.map(&:product)
      expect(products).to eq(%i[kathy karta kalendar])
    end

    it "returns nav_badges.users equal to Core::User.count" do
      expect(result.nav_badges.users).to eq(7)
    end

    it "returns nav_badges.customers equal to Core::Tenant.count" do
      expect(result.nav_badges.customers).to eq(3)
    end

    it "returns nav_badges.payments equal to 0 (placeholder)" do
      expect(result.nav_badges.payments).to eq(0)
    end

    it "returns recent_subscriptions as an Array" do
      expect(result.recent_subscriptions).to be_an(Array)
    end
  end
end
