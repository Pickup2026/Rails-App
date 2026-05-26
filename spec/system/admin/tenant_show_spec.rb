require "rails_helper"

RSpec.describe "Admin::Tenant detail", type: :system do
  let!(:admin)  { create(:core_user, email: "admin@pickup.app", password: "password123", scope: :admin) }
  let!(:tenant) { create(:core_tenant, name: "Pickup", slug: "pickup", tier: :starter) }
  let!(:owner)  { create(:core_user, email: "leonardo@pickup.app", password: "password123", scope: :customer) }

  before do
    create(:core_tenant_user, tenant: tenant, user: owner, role: :owner)
    visit new_authentication_session_path
    fill_in "Email", with: "admin@pickup.app"
    fill_in "Contraseña", with: "password123"
    click_button "Iniciar sesión"
  end

  def stub_fb_sdk!
    page.execute_script(<<~JS)
      window.FB = {
        _initialized: true,
        init: function() {},
        login: function(cb, _opts) {
          cb({ authResponse: { code: "FB-CODE-1" }, status: "connected" });
        }
      };
      var el = document.querySelector("[data-controller='whatsapp-signup']");
      el.dataset.whatsappSignupSdkReadyValue = "true";
      var btn = el.querySelector("[data-whatsapp-signup-target='connectBtn']");
      if (btn) btn.disabled = false;
    JS
  end

  scenario "renders polished tenant detail layout" do
    visit admin_tenant_path(tenant)

    expect(page).to have_css("[data-testid='tenant-show-hero']", text: "Pickup")
    expect(page).to have_link("Clientes", href: admin_tenants_path)
    expect(page).to have_link("Editar")
    expect(page).to have_css("[data-testid='tenant-plan-badge']", text: "Starter")
    expect(page).to have_css("[data-testid='tenant-status-badge']")
    expect(page).to have_css("[data-testid='tenant-info-section']")
    expect(page).to have_css("[data-testid='tenant-channels-section']")
    expect(page).to have_css("[data-testid='tenant-modules-section']")
    expect(page).to have_css("turbo-frame#whatsapp_channel_card")

    within("[data-testid='tenant-info-section']") do
      expect(page).to have_text("NOMBRE")
      expect(page).to have_text("Pickup")
      expect(page).to have_text("SLUG")
      expect(page).to have_text("pickup")
      expect(page).to have_text("OWNER")
      expect(page).to have_text("leonardo@pickup.app")
      expect(page).to have_text("TIMEZONE")
      expect(page).to have_text("America/Guayaquil")
      expect(page).to have_text("CREADO EL")
      expect(page).to have_text("PLAN")
      expect(page).to have_text("Starter · $25/mes")
    end

    within("[data-testid='tenant-channels-section']") do
      expect(page).to have_text("Canales")
      expect(page).to have_text("WhatsApp")
      expect(page).to have_text("Desconectado")
      expect(page).to have_button("Conectar", disabled: true)
    end

    within("[data-testid='tenant-modules-section']") do
      expect(page).to have_text("Módulos")
      expect(page).to have_css("[data-testid='module-kalendar']")
      expect(page).to have_css("[data-testid='module-katalog']")
    end
  end

  scenario "admin navigates from index 'Ver canales' menu to the show page", js: true do
    visit admin_tenants_path

    within("tr", text: "pickup") do
      find("summary.ui-datatable__action-menu-btn").click
      find("a", text: "Ver canales").trigger("click")
    end

    expect(page).to have_current_path(admin_tenant_path(tenant))
    expect(page).to have_css("[data-testid='tenant-show-hero']", text: "Pickup")
    expect(page).to have_text("leonardo@pickup.app")
    expect(page).to have_text("Starter · $25/mes")
    expect(page).to have_css("[data-controller='whatsapp-signup']")
    expect(page).to have_button("Conectar", disabled: true)
  end

  scenario "admin connects WhatsApp via Embedded Signup (success)", js: true do
    stub_request(:get, %r{graph\.facebook\.com/v\d+\.\d+/oauth/access_token})
      .to_return(status: 200, body: { access_token: "EAAGm0PX-test" }.to_json, headers: { "Content-Type" => "application/json" })
    stub_request(:get, %r{graph\.facebook\.com/v\d+\.\d+/PN-1})
      .to_return(status: 200, body: { display_phone_number: "+593 99 999 0000" }.to_json, headers: { "Content-Type" => "application/json" })

    visit admin_tenant_path(tenant)

    within "[data-controller='whatsapp-signup']" do
      stub_fb_sdk!
      click_button "Conectar"

      page.execute_script(<<~JS)
        window.dispatchEvent(new MessageEvent("message", {
          origin: "https://www.facebook.com",
          data: JSON.stringify({ type: "WA_EMBEDDED_SIGNUP", event: "FINISH", data: { waba_id: "WABA-1", phone_number_id: "PN-1" } })
        }));
      JS
    end

    expect(page).to have_text("Conectado", wait: 5)
    expect(page).to have_text("+593 99 999 0000")
    expect(page).to have_text("WABA-1")
    expect(page).to have_text("PN-1")
    expect(page).to have_button("Desconectar")
  end

  scenario "admin sees error when Meta exchange fails", js: true do
    stub_request(:get, %r{graph\.facebook\.com/v\d+\.\d+/oauth/access_token})
      .to_return(status: 400, body: { error: { message: "invalid code" } }.to_json, headers: { "Content-Type" => "application/json" })

    visit admin_tenant_path(tenant)

    within "[data-controller='whatsapp-signup']" do
      page.execute_script(<<~JS)
        window.FB = {
          _initialized: true,
          init: function() {},
          login: function(cb) { cb({ authResponse: { code: "BAD" }, status: "connected" }); }
        };
        var el = document.querySelector("[data-controller='whatsapp-signup']");
        el.dataset.whatsappSignupSdkReadyValue = "true";
        var btn = el.querySelector("[data-whatsapp-signup-target='connectBtn']");
        if (btn) btn.disabled = false;
      JS

      click_button "Conectar"

      page.execute_script(<<~JS)
        window.dispatchEvent(new MessageEvent("message", {
          origin: "https://www.facebook.com",
          data: JSON.stringify({ type: "WA_EMBEDDED_SIGNUP", event: "FINISH", data: { waba_id: "WABA-1", phone_number_id: "PN-1" } })
        }));
      JS
    end

    expect(page).to have_text("No pudimos conectar con Meta", wait: 5)
  end

  scenario "admin disconnects an existing channel", js: true do
    create(:tenant_whatsapp_channel, :connected,
           tenant: tenant, waba_id: "WABA-1", phone_number_id: "PN-1", phone_number: "+593 99 999 0000")

    visit admin_tenant_path(tenant)

    expect(page).to have_text("Conectado")
    accept_confirm { click_button "Desconectar" }

    expect(page).to have_text("Desconectado", wait: 5)
    expect(page).to have_button("Conectar", disabled: true)
  end

  scenario "admin toggles Kalendar module off and it persists", js: true do
    tenant.update!(kalendar_enabled: true)

    visit admin_tenant_path(tenant)

    within("[data-testid='module-kalendar']") do
      find(".admin-tenant-show__toggle-label").click
    end

    expect(page).to have_css("[data-testid='module-kalendar'] [data-testid='module-badge']", text: "Inactivo", wait: 5)
    expect(tenant.reload.kalendar_enabled).to eq(false)
  end
end
