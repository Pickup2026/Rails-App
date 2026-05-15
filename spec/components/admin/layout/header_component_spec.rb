# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::Layout::HeaderComponent, type: :component do
  let(:nav_badges) do
    instance_double(
      "Admin::Dashboard::LoadMetrics::NavBadges",
      users: 7,
      customers: 3,
      payments: 0
    )
  end

  subject(:rendered) { render_inline(described_class.new(nav_badges: nav_badges)) }

  it "renders ADMIN label" do
    expect(rendered.to_html).to include("ADMIN")
  end

  it "renders Dashboard link pointing to admin_dashboard_index_path" do
    expect(rendered.css("a[href='/admin/dashboard']").length).to eq(1)
  end

  it "renders pill nav with keyboard shortcuts" do
    kbds = rendered.css("kbd").map(&:text)
    expect(kbds).to include("⌘D")
  end

  it "renders the theme toggle controller hook" do
    expect(rendered.css("[data-controller~='theme']").length).to eq(1)
  end

  it "renders notification and settings icon buttons" do
    btns = rendered.css(".admin-header__icon-btn")
    expect(btns.length).to eq(2)
  end
end
