# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::Layout::NavComponent, type: :component do
  let(:nav_badges) do
    instance_double(
      "Admin::Dashboard::LoadMetrics::NavBadges",
      users: 7,
      customers: 3,
      payments: 0
    )
  end

  subject(:rendered) { render_inline(described_class.new(nav_badges: nav_badges)) }

  it "renders Dashboard link pointing to admin_dashboard_index_path" do
    expect(rendered.css("a[href='/admin/dashboard']").length).to eq(1)
  end

  it "renders Users link" do
    expect(rendered.css("a").map(&:text).join).to include("Users")
  end

  it "renders Customers link" do
    expect(rendered.css("a").map(&:text).join).to include("Customers")
  end

  it "renders Payments link" do
    expect(rendered.css("a").map(&:text).join).to include("Payments")
  end

  it "renders keyboard shortcuts for each nav item" do
    kbds = rendered.css("kbd").map(&:text)
    expect(kbds).to include("⌘D", "⌘U", "⌘C", "⌘P")
  end

  it "renders nav items with data-active attribute" do
    items = rendered.css("a.admin-nav__item")
    expect(items.length).to eq(4)
    items.each { |a| expect(a["data-active"]).to be_in([ "true", "false" ]) }
  end
end
