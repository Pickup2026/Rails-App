require "rails_helper"

RSpec.describe Ui::PickupMarkComponent, type: :component do
  it "renders with default size" do
    component = render_inline(described_class.new)
    expect(component.to_html).to be_present
  end

  it "renders with custom size and radius" do
    component = render_inline(described_class.new(size: 48, radius: 12))
    expect(component.to_html).to be_present
  end
end
