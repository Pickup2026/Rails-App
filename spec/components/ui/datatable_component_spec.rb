require "rails_helper"

RSpec.describe Ui::DatatableComponent, type: :component do
  let(:columns) do
    [
      Ui::DatatableComponent::Column.new(key: :id,    label: "ID",    type: :id_badge),
      Ui::DatatableComponent::Column.new(key: :email, label: "Email")
    ]
  end

  let(:rows) { build_stubbed_list(:core_user, 3) }

  subject(:component) do
    described_class.new(collection: rows, columns: columns, title: "Users")
  end

  describe "renders structure" do
    before { render_inline(component) }

    it "renders title" do
      expect(page).to have_text("Users")
    end

    it "renders column headers" do
      expect(page).to have_css("th", text: "ID")
      expect(page).to have_css("th", text: "Email")
    end

    it "renders one row per item" do
      expect(page).to have_css("tbody tr", count: 3)
    end

    it "renders datatable container" do
      expect(page).to have_css("[data-testid='datatable']")
    end
  end

  describe "pagination" do
    context "with pagy" do
      let(:pagy) { instance_double(Pagy::Offset, series_nav: '<nav>1 2 3</nav>', count: 15, offset: 5, limit: 25) }

      it "renders pagination footer" do
        render_inline(described_class.new(collection: rows, columns: columns, pagy: pagy))
        expect(page).to have_css("[data-testid='pagination']")
      end

      it "renders the current result range" do
        render_inline(described_class.new(collection: rows, columns: columns, pagy: pagy))
        expect(page).to have_css(".ui-datatable__results", text: "6-8 of 15")
      end
    end

    context "without pagy" do
      it "does not render pagination" do
        render_inline(component)
        expect(page).not_to have_css("[data-testid='pagination']")
      end
    end
  end

  describe "new_path button" do
    it "renders link when new_path provided" do
      render_inline(described_class.new(collection: rows, columns: columns, new_path: "/admin/users/new"))
      expect(page).to have_link(href: "/admin/users/new")
    end

    it "omits link when new_path absent" do
      render_inline(component)
      expect(page).not_to have_css("[data-testid='new-button']")
    end

    it "renders data-turbo-frame when new_data includes turbo_frame" do
      render_inline(
        described_class.new(
          collection: rows,
          columns: columns,
          new_path: "/admin/users/new",
          new_data: { turbo_frame: "modal" }
        )
      )
      expect(page).to have_css("a[data-turbo-frame='modal']")
    end
  end

  describe "edit_data on actions column" do
    let(:columns_with_actions) do
      [
        Ui::DatatableComponent::Column.new(key: :id, label: "ID", type: :id_badge),
        Ui::DatatableComponent::Column.new(key: :self, label: "Actions", type: :actions,
          options: {
            edit_path: ->(u) { "/admin/users/#{u.id}/edit" },
            edit_data: ->(u) { { turbo_frame: "modal" } }
          })
      ]
    end

    it "renders the edit link" do
      render_inline(described_class.new(collection: rows, columns: columns_with_actions))
      expect(page).to have_text("Editar", count: rows.size)
    end

    it "applies data-turbo-frame to the edit link" do
      render_inline(described_class.new(collection: rows, columns: columns_with_actions))
      rows.each do |row|
        link = page.find("a[href='/admin/users/#{row.id}/edit']", visible: :all)
        expect(link["data-turbo-frame"]).to eq("modal")
      end
    end
  end

  describe "cell types" do
    it "renders status badges" do
      status_rows = [ Struct.new(:status).new(:active) ]
      status_columns = [ Ui::DatatableComponent::Column.new(key: :status, label: "Status", type: :status_badge) ]

      render_inline(described_class.new(collection: status_rows, columns: status_columns))

      expect(page).to have_css(".ui-datatable__status-badge--active", text: "Active")
      expect(page).to have_css(".ui-datatable__status-dot")
    end

    it "renders role badges" do
      role_rows = [ Struct.new(:scope).new(:super_admin) ]
      role_columns = [ Ui::DatatableComponent::Column.new(key: :scope, label: "Role", type: :role_badge) ]

      render_inline(described_class.new(collection: role_rows, columns: role_columns))

      expect(page).to have_css(".ui-datatable__role-badge--super_admin", text: "Super admin")
    end

    it "renders avatar cells when name parts are missing" do
      named_user = build_stubbed(:core_user, first_name: "Jane", last_name: "Doe", email: "jane@example.com")
      nameless_user = build_stubbed(:core_user, first_name: nil, last_name: nil, email: "nameless@example.com")
      avatar_columns = [ Ui::DatatableComponent::Column.new(key: :self, label: "User", type: :avatar_with_subtitle) ]

      render_inline(described_class.new(collection: [ named_user, nameless_user ], columns: avatar_columns))

      expect(page).to have_css(".ui-datatable__avatar", text: "JD")
      expect(page).to have_css(".ui-datatable__avatar-subtitle", text: "jane@example.com")
      expect(page).to have_css(".ui-datatable__avatar", text: "")
      expect(page).to have_css(".ui-datatable__avatar-subtitle", text: "nameless@example.com")
    end
  end

  describe "actions column" do
    it "renders edit actions without edit data" do
      action_columns = [
        Ui::DatatableComponent::Column.new(key: :self, label: "Actions", type: :actions,
          options: { edit_path: ->(u) { "/admin/users/#{u.id}/edit" } })
      ]

      render_inline(described_class.new(collection: [ rows.first ], columns: action_columns))

      link = page.find("a[href='/admin/users/#{rows.first.id}/edit']", visible: :all)
      expect(link).to have_text("Editar")
      expect(link["data-turbo-frame"]).to be_nil
    end

    it "renders enabled delete actions when no disabled callback is provided" do
      action_columns = [
        Ui::DatatableComponent::Column.new(key: :self, label: "Actions", type: :actions,
          options: { delete_path: ->(u) { "/admin/users/#{u.id}" } })
      ]

      render_inline(described_class.new(collection: [ rows.first ], columns: action_columns))

      link = page.find("a[href='/admin/users/#{rows.first.id}']", visible: :all)
      expect(link).to have_text("Revocar acceso")
      expect(link["data-turbo-method"]).to eq("delete")
    end

    it "renders disabled delete actions" do
      action_columns = [
        Ui::DatatableComponent::Column.new(key: :self, label: "Actions", type: :actions,
          options: {
            delete_path: ->(u) { "/admin/users/#{u.id}" },
            delete_disabled: ->(_u) { true }
          })
      ]

      render_inline(described_class.new(collection: [ rows.first ], columns: action_columns))

      expect(page).to have_css(".ui-datatable__action-btn--disabled[aria-disabled='true']", text: "Revocar acceso", visible: :all)
    end

    it "omits the action menu when there are no actions" do
      action_columns = [ Ui::DatatableComponent::Column.new(key: :self, label: "Actions", type: :actions) ]

      render_inline(described_class.new(collection: [ rows.first ], columns: action_columns))

      expect(page).not_to have_css(".ui-datatable__actions", visible: :all)
    end
  end

  describe "result range" do
    it "renders zero totals" do
      pagy = instance_double(Pagy::Offset, series_nav: "", count: 0, limit: 25)

      render_inline(described_class.new(collection: [], columns: columns, pagy: pagy))

      expect(page).to have_css(".ui-datatable__results", text: "0 of 0")
    end

    it "falls back to collection size without pagy" do
      label = component.send(:result_range_label)

      expect(label).to eq("1-3 of 3")
    end

    it "falls back to the first row option without pagy" do
      expect(component.send(:rows_value)).to eq(5)
    end
  end
end
