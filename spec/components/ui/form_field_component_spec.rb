require "rails_helper"

RSpec.describe Ui::FormFieldComponent, type: :component do
  subject(:component) do
    render_inline(described_class.new(label: "Email", icon: "mail", field_id: "email"))
  end

  it "renders the label" do
    expect(component.to_html).to include("Email")
  end

  it "renders the icon" do
    expect(component.to_html).to include("<svg")
  end

  context "with an error" do
    subject(:component_with_error) do
      render_inline(described_class.new(label: "Email", icon: "mail", error: "Campo requerido.", field_id: "email"))
    end

    it "renders the error message" do
      expect(component_with_error.to_html).to include("Campo requerido.")
    end

    it "renders error with role alert" do
      expect(component_with_error.to_html).to include('role="alert"')
    end
  end

  context "without an error" do
    it "does not render error container" do
      expect(component.to_html).not_to include('role="alert"')
    end
  end
end
