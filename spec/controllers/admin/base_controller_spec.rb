# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::BaseController, type: :controller do
  controller do
    def index
      render plain: "ok"
    end
  end

  let(:admin_user)    { instance_double("Core::User", admin?: true) }
  let(:customer_user) { instance_double("Core::User", admin?: false) }

  context "when user is admin" do
    before do
      allow(controller).to receive(:current_user).and_return(admin_user)
      allow(controller).to receive(:require_login)
    end

    it "returns 200" do
      get :index
      expect(response).to have_http_status(:ok)
    end

    it "renders body 'ok'" do
      get :index
      expect(response.body).to eq("ok")
    end
  end

  context "when user is not admin" do
    before do
      allow(controller).to receive(:current_user).and_return(customer_user)
      allow(controller).to receive(:require_login)
    end

    it "redirects to root_path" do
      get :index
      expect(response).to redirect_to(root_path)
    end
  end

  describe "layout" do
    before do
      allow(controller).to receive(:current_user).and_return(admin_user)
      allow(controller).to receive(:require_login)
    end

    it "uses the admin layout" do
      expect(controller.class._layout).to eq("admin")
    end
  end
end
