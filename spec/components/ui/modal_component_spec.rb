require "rails_helper"

RSpec.describe Ui::ModalComponent, type: :component do
  let(:component) do
    described_class.new(
      title: "New user",
      description: "Add a new user to Pickup",
      icon: icon_name
    )
  end

  let(:icon_name) { nil }

  before { render_inline(component) { "<form>dynamic form</form>".html_safe } }

  it "renders the dialog element" do
    expect(page).to have_css("dialog.ui-modal")
  end

  it "has data-controller='modal' on dialog" do
    expect(page).to have_css("dialog[data-controller='modal']")
  end

  it "has backdrop close action on dialog" do
    expect(page).to have_css("dialog[data-action='click->modal#closeOnBackdrop']")
  end

  context "when id is provided" do
    let(:component) do
      described_class.new(title: "Edit user", id: "modal-edit-1")
    end

    it "renders the id attribute" do
      expect(page).to have_css("dialog#modal-edit-1")
    end
  end

  context "when id is absent" do
    it "does not render an id attribute" do
      expect(page).not_to have_css("dialog[id]")
    end
  end

  it "renders the title" do
    expect(page).to have_css(".ui-modal__title", text: "New user")
  end

  it "renders the description" do
    expect(page).to have_css(".ui-modal__description", text: "Add a new user to Pickup")
  end

  it "renders the close button" do
    expect(page).to have_css("button[aria-label='Close']")
  end

  it "renders the yielded content" do
    expect(page).to have_css("form", text: "dynamic form")
  end

  context "when icon is provided" do
    let(:icon_name) { "user" }

    it "renders the icon wrapper" do
      expect(page).to have_css(".ui-modal__icon-wrap svg")
    end
  end

  context "when icon is absent" do
    it "does not render the icon wrapper" do
      expect(page).not_to have_css(".ui-modal__icon-wrap")
    end
  end

  describe "Stimulus integration" do
    it "close button triggers modal#close" do
      expect(page).to have_css("button[data-action='modal#close']")
    end

    it "does not have data-modal-target on dialog" do
      expect(page).not_to have_css("dialog[data-modal-target]")
    end

    it "does not render open attribute" do
      expect(page).not_to have_css("dialog[open]")
    end
  end
end
