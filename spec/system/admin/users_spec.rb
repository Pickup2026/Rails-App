require "rails_helper"

RSpec.describe "Admin::Users", type: :system do
  let!(:admin) { create(:core_user, email: "admin@kodim.tech", password: "password123", scope: :admin) }

  before do
    visit new_authentication_session_path
    fill_in "Email", with: "admin@kodim.tech"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"
  end

  scenario "admin creates another admin user via modal", js: true do
    visit admin_users_path

    click_link "Nuevo admin"

    expect(page).to have_css("dialog.ui-modal[open]")
    within("dialog.ui-modal") do
      expect(page).to have_css(".ui-modal__icon-wrap")
      expect(page).to have_css(".admin-users__form--modal")
      fill_in "Nombre", with: "Ada"
      fill_in "Apellido", with: "Lovelace"
      fill_in "Email", with: "ada@kodim.tech"
      fill_in "Contraseña", with: "password123"
      click_button "Crear admin"
    end

    expect(page).to have_text("ada@kodim.tech")
  end

  scenario "admin sees validation errors in creation modal", js: true do
    visit admin_users_path

    click_link "Nuevo admin"

    within("dialog.ui-modal") do
      fill_in "Email", with: ""
      fill_in "Contraseña", with: "123"
      click_button "Crear admin"

      expect(page).to have_css(".admin-users__errors")
    end
  end

  scenario "admin edits an admin user via modal", js: true do
    create(:core_user, email: "editme@kodim.tech", password: "password123", scope: :admin, first_name: "Edit", last_name: "Me")

    visit admin_users_path

    within("tr", text: "editme@kodim.tech") do
      find("summary.ui-datatable__action-menu-btn").click
      find("a", text: "Editar").trigger("click")
    end

    expect(page).to have_css("dialog.ui-modal[open]")
    within("dialog.ui-modal", text: "Editar admin") do
      fill_in "Nombre", with: "Updated"
      fill_in "Apellido", with: "Name"
      click_button "Guardar cambios"
    end

    expect(page).to have_text("Updated Name")
  end

  scenario "admin sees validation errors in edit modal", js: true do
    create(:core_user, email: "editme@kodim.tech", password: "password123", scope: :admin, first_name: "Edit", last_name: "Me")

    visit admin_users_path

    within("tr", text: "editme@kodim.tech") do
      find("summary.ui-datatable__action-menu-btn").click
      find("a", text: "Editar").trigger("click")
    end

    expect(page).to have_css("dialog.ui-modal[open]")
    within("dialog.ui-modal", text: "Editar admin") do
      fill_in "Email", with: ""
      click_button "Guardar cambios"

      expect(page).to have_css(".admin-users__errors")
    end
  end

  scenario "admin revokes access from another admin", js: true do
    create(:core_user, email: "other@kodim.tech", password: "password123", scope: :admin, first_name: "Other", last_name: "Admin")

    visit admin_users_path
    expect(page).to have_text("other@kodim.tech")

    within("tr", text: "other@kodim.tech") do
      find("summary.ui-datatable__action-menu-btn").click
      accept_confirm { click_on "Revocar acceso" }
    end

    expect(page).to have_current_path(admin_users_path)
    expect(page).not_to have_text("other@kodim.tech")
    expect(Core::User.find_by(email: "other@kodim.tech")).to be_customer
  end

  scenario "admin cannot revoke their own access", js: true do
    visit admin_users_path

    within("tr", text: "admin@kodim.tech") do
      find("summary.ui-datatable__action-menu-btn").click
      expect(page).to have_css(".ui-datatable__action-btn--disabled", text: "Revocar acceso")
    end
  end

  scenario "admin sees paginated user listing" do
    create_list(:core_user, 26, scope: :admin)
    visit admin_users_path

    expect(page).to have_css("[data-testid='datatable']")
    expect(page).to have_css("tbody tr", minimum: 1)
    expect(page).to have_css("[data-testid='pagination']")
  end

  scenario "admin searches user by email", js: true do
    create(:core_user, email: "target@test.com", scope: :admin, first_name: "Target", last_name: "User")
    create(:core_user, email: "other@test.com",  scope: :admin, first_name: "Other", last_name: "User")
    visit admin_users_path

    fill_in "query[first_name_or_last_name_or_email_cont]", with: "target"
    find("[data-testid='search-submit']").trigger("click")

    expect(page).to have_text("target@test.com")
    expect(page).not_to have_text("other@test.com")
  end

  scenario "admin navigates to page 2", js: true do
    create_list(:core_user, 26, scope: :admin)
    visit admin_users_path

    within "[data-testid='pagination']" do
      click_link "2"
    end

    expect(page).to have_current_path(/page=2/)
  end
end
