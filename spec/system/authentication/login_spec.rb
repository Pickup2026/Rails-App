require "rails_helper"

RSpec.describe "Authentication::Login", type: :system do
  let!(:user) { create(:core_user, :with_tenant, email: "admin@pickup.app", password: "password123") }

  scenario "user logs in with valid credentials" do
    visit new_authentication_session_path

    user.admin!

    fill_in "Email", with: "admin@pickup.app"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"

    expect(page).to have_current_path(admin_dashboard_index_path, wait: 10)
  end

  scenario "user sees error with invalid credentials" do
    visit new_authentication_session_path

    fill_in "Email", with: "admin@pickup.app"
    fill_in "Contraseña", with: "wrongpassword"
    click_button "Iniciar sesión"

    expect(page).to have_text("Email o contraseña incorrectos", wait: 10)
  end

  scenario "user toggles password visibility", js: true do
    visit new_authentication_session_path

    password_input = find("#session_password")
    expect(password_input[:type]).to eq("password")

    find("button[aria-label='Mostrar contraseña']").click

    expect(password_input[:type]).to eq("text")
  end
end
