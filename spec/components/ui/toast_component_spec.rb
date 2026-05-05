require "rails_helper"

RSpec.describe Ui::ToastComponent, type: :component do
  subject(:component) { render_inline(described_class.new(message: "Email inválido.")) }

  it "renders the message" do
    expect(component.to_html).to include("Email inválido.")
  end

  it "renders role alert" do
    expect(component.to_html).to include('role="alert"')
  end

  it "renders close button" do
    expect(component.to_html).to include('aria-label="Cerrar"')
  end

  it "renders stimulus controller" do
    expect(component.to_html).to include('data-controller="toast"')
  end

  context "with danger variant (default)" do
    it "uses danger modifier class" do
      expect(component.to_html).to include("ui-toast--danger")
    end
  end

  context "with success variant" do
    subject(:component) { render_inline(described_class.new(message: "Listo.", variant: "success")) }

    it "uses success modifier class" do
      expect(component.to_html).to include("ui-toast--success")
    end
  end

  context "with warning variant" do
    subject(:component) { render_inline(described_class.new(message: "Atención.", variant: "warning")) }

    it "uses warning modifier class" do
      expect(component.to_html).to include("ui-toast--warning")
    end
  end

  context "with unknown variant" do
    subject(:component) { render_inline(described_class.new(message: "Oops", variant: "unknown")) }

    it "falls back to danger modifier class" do
      expect(component.to_html).to include("ui-toast--danger")
    end
  end
end
