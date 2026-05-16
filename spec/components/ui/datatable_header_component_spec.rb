require "rails_helper"

RSpec.describe Ui::DatatableHeaderComponent, type: :component do
  let(:default_params) do
    {
      title: "All users",
      total_count: 42,
      count_label: "users"
    }
  end

  describe "basic rendering" do
    it "renders the title and count" do
      component = described_class.new(**default_params)
      render_inline(component)

      expect(page).to have_css(".ui-datatable__title", text: "All users")
      expect(page).to have_css(".ui-datatable__count", text: "42 users")
    end

    it "renders without search or filters by default" do
      component = described_class.new(**default_params)
      render_inline(component)

      expect(page).not_to have_css(".ui-datatable__toolbar")
      expect(page).not_to have_css(".ui-datatable__btn--primary")
    end

    it "renders new button when new_path is provided" do
      component = described_class.new(**default_params, new_path: "/admin/users/new", new_label: "Nuevo")
      render_inline(component)

      expect(page).to have_css("[data-testid='new-button']")
      expect(page).to have_link("Nuevo", href: "/admin/users/new")
    end

    it "renders new button with turbo_frame data" do
      component = described_class.new(**default_params, new_path: "/admin/users/new", new_data: { turbo_frame: "modal" })
      render_inline(component)

      expect(page).to have_css("a[data-turbo-frame='modal']")
    end

    it "omits new button when new_path is absent" do
      component = described_class.new(**default_params)
      render_inline(component)

      expect(page).not_to have_css("[data-testid='new-button']")
    end
  end

  describe "with search form" do
    let(:search_form) { instance_double("ActionView::Helpers::FormBuilder") }

    before do
      allow(search_form).to receive(:search_field).and_return('<input class="ui-datatable__search-input" type="text" name="query[first_name_or_last_name_or_email_cont]">'.html_safe)
    end

    it "renders the toolbar when search_form is provided" do
      component = described_class.new(**default_params, search_form: search_form, search_field: :first_name_or_last_name_or_email_cont)
      render_inline(component)

      expect(page).to have_css(".ui-datatable__toolbar")
      expect(page).to have_css(".ui-datatable__search-input")
    end
  end

  describe "with filters" do
    let(:search_form) { instance_double("ActionView::Helpers::FormBuilder") }

    before do
      allow(search_form).to receive(:search_field).and_return('<input class="ui-datatable__search-input" type="text">'.html_safe)
      allow(search_form).to receive(:select).and_return('<select class="ui-datatable__filter-select"><option>Admin</option></select>'.html_safe)
    end

    it "renders filter selects from filters array" do
      filters = [
        Ui::DatatableComponent::Filter.new(attribute: :scope_eq, label: "Role", options: [ [ "Admin", 0 ] ])
      ]
      component = described_class.new(**default_params, search_form: search_form, search_field: :first_name_or_last_name_or_email_cont, filters: filters)
      render_inline(component)

      expect(page).to have_css(".ui-datatable__filter-select", count: 1)
    end

    it "renders multiple filters" do
      filters = [
        Ui::DatatableComponent::Filter.new(attribute: :scope_eq, label: "Role", options: [ [ "Admin", 0 ] ]),
        Ui::DatatableComponent::Filter.new(attribute: :status_eq, label: "Status", options: [ [ "Active", 0 ] ])
      ]
      component = described_class.new(**default_params, search_form: search_form, search_field: :first_name_or_last_name_or_email_cont, filters: filters)
      render_inline(component)

      expect(search_form).to have_received(:select).twice
    end

    it "does not render disabled placeholder buttons" do
      filters = []
      component = described_class.new(**default_params, search_form: search_form, search_field: :first_name_or_last_name_or_email_cont, filters: filters)
      render_inline(component)

      expect(page).not_to have_css(".ui-datatable__filter-btn")
    end
  end
end
