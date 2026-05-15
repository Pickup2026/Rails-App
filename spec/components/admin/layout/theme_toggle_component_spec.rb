# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::Layout::ThemeToggleComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new) }

  it "renders an element with data-controller='theme'" do
    expect(rendered.css("[data-controller='theme']").length).to eq(1)
  end

  it "renders a button with data-action='click->theme#toggle'" do
    expect(rendered.css("button[data-action='click->theme#toggle']").length).to eq(1)
  end
end
