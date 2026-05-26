# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::Dashboard", type: :system do
  let!(:admin) { create(:core_user, :with_tenant, email: "admin@pickup.app", password: "password123") }

  before { admin.admin! }

  scenario "admin logs in and lands on the dashboard" do
    visit new_authentication_session_path
    fill_in "Email", with: "admin@pickup.app"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"

    expect(page).to have_current_path(admin_dashboard_index_path, wait: 10)
    expect(page).to have_text("ADMIN")
    expect(page).to have_text("MRR")
    expect(page).to have_text("Active customers")
    expect(page).to have_text("Recent subscriptions")
  end

  scenario "non-admin user is redirected away from admin dashboard" do
    admin.customer!
    visit new_authentication_session_path
    fill_in "Email", with: "admin@pickup.app"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"

    expect(page).to have_current_path(new_authentication_session_path, wait: 10)
    expect(page).to have_field("Email")
  end

  scenario "theme toggle switches data-theme on <html>", js: true do
    visit new_authentication_session_path
    fill_in "Email", with: "admin@pickup.app"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"

    expect(page).to have_current_path(admin_dashboard_index_path, wait: 10)
    expect(page).to have_css("[data-controller='theme']", wait: 5)
    expect(page).to have_css("html[data-theme='light']", wait: 5)

    find("[data-controller='theme'] button[data-action='click->theme#toggle']").click

    expect(page).to have_css("html[data-theme='dark']", wait: 5)
  end
end
