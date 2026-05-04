require "rails_helper"

RSpec.describe Ui::DividerComponent, type: :component do
  it "renders with default label" do
    component = render_inline(described_class.new)
    expect(component.to_html).to include("o continuar con")
  end

  it "renders with custom label" do
    component = render_inline(described_class.new(label: "o"))
    expect(component.to_html).to include("o")
  end
end
