require "rails_helper"

RSpec.describe Authentication::PageFooterComponent, type: :component do
  it "renders desktop variant by default" do
    component = render_inline(described_class.new)
    expect(component.to_html).to be_present
  end

  it "renders mobile variant" do
    component = render_inline(described_class.new(mobile: true))
    expect(component.to_html).to be_present
  end
end
