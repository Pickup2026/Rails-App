# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::Dashboard::KpiCardComponent, type: :component do
  let(:kpi) do
    instance_double(
      "Admin::Dashboard::LoadMetrics::Kpi",
      label: "MRR",
      value: "$1,234",
      delta_percent: 12.5,
      sparkline: [ 1, 2, 3, 4, 5 ],
      icon: "dollar-sign",
      delta_text: nil,
      subtitle: nil,
      period_toggle: false,
      chart_type: "sparkline"
    )
  end

  subject(:rendered) { render_inline(described_class.new(kpi: kpi)) }

  it "renders the kpi label" do
    expect(rendered.to_html).to include("MRR")
  end

  it "renders the kpi value" do
    expect(rendered.to_html).to include("$1,234")
  end

  it "renders the delta percent" do
    expect(rendered.to_html).to include("12.5")
  end

  context "when sparkline values are all equal (range zero)" do
    let(:kpi) do
      instance_double(
        "Admin::Dashboard::LoadMetrics::Kpi",
        label: "MRR",
        value: "$1,234",
        delta_percent: 0.0,
        sparkline: [ 5, 5, 5, 5, 5 ],
        icon: "dollar-sign",
        delta_text: nil,
        subtitle: nil,
        period_toggle: false,
        chart_type: "sparkline"
      )
    end

    it "renders sparkline without error" do
      expect(rendered.to_html).to include("kpi-card__sparkline-svg")
    end
  end

  context "when chart_type is area" do
    let(:kpi) do
      instance_double(
        "Admin::Dashboard::LoadMetrics::Kpi",
        label: "MRR",
        value: "$1,234",
        delta_percent: 12.5,
        sparkline: [ 1, 2, 3, 4, 5 ],
        icon: "dollar-sign",
        delta_text: nil,
        subtitle: nil,
        period_toggle: false,
        chart_type: "area"
      )
    end

    it "renders an svg area chart" do
      expect(rendered.to_html).to include("kpi-card__area-svg")
    end

    context "when all sparkline values are equal (range zero)" do
      let(:kpi) do
        instance_double(
          "Admin::Dashboard::LoadMetrics::Kpi",
          label: "MRR",
          value: "$1,234",
          delta_percent: 0.0,
          sparkline: [ 5, 5, 5, 5, 5 ],
          icon: "dollar-sign",
          delta_text: nil,
          subtitle: nil,
          period_toggle: false,
          chart_type: "area"
        )
      end

      it "renders without error" do
        expect(rendered.to_html).to include("kpi-card__area-svg")
      end
    end
  end
end
