require "rails_helper"

RSpec.describe Authentication::LoginCardComponent, type: :component do
  subject(:component) { render_inline(described_class.new) }

  it "renders" do
    expect(component.to_html).to be_present
  end
end
