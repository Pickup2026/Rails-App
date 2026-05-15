# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::Dashboard::RevenueByProductComponent, type: :component do
  let(:rows) do
    [
      instance_double("Admin::Dashboard::LoadMetrics::ProductRevenue", product: :kathy, percent: 50, amount: "$500", color: "#2563eb"),
      instance_double("Admin::Dashboard::LoadMetrics::ProductRevenue", product: :karta, percent: 30, amount: "$300", color: "#f97316"),
      instance_double("Admin::Dashboard::LoadMetrics::ProductRevenue", product: :kalendar, percent: 20, amount: "$200", color: "#06b6d4")
    ]
  end

  subject(:rendered) { render_inline(described_class.new(rows: rows)) }

  it "renders a progress bar per product (3 bars)" do
    expect(rendered.css("[data-product]").length).to eq(3)
  end

  it "renders kathy at 50%" do
    kathy = rendered.css("[data-product='kathy']")
    expect(kathy.css(".revenue-by-product__bar-fill").first["style"]).to include("width: 50%")
  end
end
