require "rails_helper"

RSpec.describe Ui::PrimaryButtonComponent, type: :component do
  subject(:component) { render_inline(described_class.new(label: "Ingresar")) }

  it "renders the label" do
    expect(component.to_html).to include("Ingresar")
  end

  it "renders submit type by default" do
    expect(component.to_html).to include('type="submit"')
  end

  it "renders disabled when disabled: true" do
    html = render_inline(described_class.new(label: "Ingresar", disabled: true)).to_html
    expect(html).to include("disabled")
  end

  it "renders the spinner span" do
    expect(component.to_html).to include("ui-primary-button__spinner")
  end
end
