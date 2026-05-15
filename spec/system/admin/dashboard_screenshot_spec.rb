# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::Dashboard screenshot", type: :system do
  let!(:admin) { create(:core_user, :with_tenant, email: "admin@kodim.tech", password: "password123") }

  before { admin.admin! }

  scenario "capture dashboard screenshot" do
    page.driver.browser.resize(width: 1400, height: 1200)

    visit new_authentication_session_path
    fill_in "Email", with: "admin@kodim.tech"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"

    expect(page).to have_current_path(admin_dashboard_index_path, wait: 10)
    page.save_screenshot("tmp/dashboard_screenshot.png")
  end
end
