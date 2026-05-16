require "rails_helper"

RSpec.describe Admin::UsersController, type: :controller do
  let(:current_user) { instance_double("Core::User", id: 1, admin?: true) }

  before do
    allow(controller).to receive(:current_user).and_return(current_user)
    allow(controller).to receive(:require_login)
  end

  describe "GET #index" do
    let(:admin_scope) { double("Core::User::ActiveRecord_Relation") }
    let(:ransack_result) { double("Ransack::Search") }
    let(:result_relation) { double("ActiveRecord::Relation") }
    let(:ordered_relation) { double("ActiveRecord::Relation") }
    let(:pagy_instance) { instance_double(Pagy::Offset) }

    before do
      allow(Core::User).to receive(:admin).and_return(admin_scope)
      allow(admin_scope).to receive(:ransack).and_return(ransack_result)
      allow(ransack_result).to receive(:result).with(distinct: true).and_return(result_relation)
      allow(result_relation).to receive(:order).with(created_at: :desc).and_return(ordered_relation)
      allow(controller).to receive(:pagy).with(ordered_relation).and_return([ pagy_instance, [] ])
    end

    it "returns 200" do
      get :index
      expect(response).to have_http_status(:ok)
    end

    it "scopes Core::User.admin" do
      expect(Core::User).to receive(:admin).and_return(admin_scope)
      get :index
    end
  end

  describe "GET #new" do
    before { allow(Core::User).to receive(:new).and_return(instance_double("Core::User")) }

    context "with turbo frame request" do
      it "returns 200" do
        @request.headers["Turbo-Frame"] = "modal"
        get :new
        expect(response).to have_http_status(:ok)
      end
    end

    context "without turbo frame request" do
      it "redirects to admin_users_path" do
        get :new
        expect(response).to redirect_to(admin_users_path)
      end
    end
  end

  describe "POST #create" do
    let(:new_user) { instance_double("Core::User", id: 99) }
    let(:service)  { instance_double("Admin::Users::Create") }
    let(:params)   { { core_user: { first_name: "Ada", last_name: "Lovelace", email: "ada@kodim.tech", password: "password123" } } }

    before do
      allow(Core::User).to receive(:new).with(hash_including(:first_name, :last_name, :email, :password)).and_return(new_user)
      allow(Admin::Users::Create).to receive(:new).with(new_user).and_return(service)
    end

    context "when service succeeds (HTML)" do
      before { allow(service).to receive(:call).and_return(true) }

      it "redirects to admin_users_path" do
        post :create, params: params
        expect(response).to redirect_to(admin_users_path)
      end
    end

    context "when service succeeds (Turbo Stream)" do
      before { allow(service).to receive(:call).and_return(true) }

      it "responds with turbo stream" do
        post :create, params: params, as: :turbo_stream
        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      end
    end

    context "when service fails" do
      before { allow(service).to receive(:call).and_return(false) }

      it "renders :new with 422" do
        post :create, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "GET #edit" do
    let(:target_user) { instance_double("Core::User", id: 5) }

    before { allow(Core::User).to receive(:find).with("5").and_return(target_user) }

    context "with turbo frame request" do
      it "returns 200" do
        @request.headers["Turbo-Frame"] = "modal"
        get :edit, params: { id: "5" }
        expect(response).to have_http_status(:ok)
      end
    end

    context "without turbo frame request" do
      it "redirects to admin_users_path" do
        get :edit, params: { id: "5" }
        expect(response).to redirect_to(admin_users_path)
      end
    end
  end

  describe "PATCH #update" do
    let(:target_user) { instance_double("Core::User", id: 5) }
    let(:service)     { instance_double("Admin::Users::Update") }
    let(:params)      { { id: "5", core_user: { first_name: "Ada", last_name: "Byron", email: "ada@kodim.tech" } } }

    before do
      allow(Core::User).to receive(:find).with("5").and_return(target_user)
      allow(Admin::Users::Update).to receive(:new).with(target_user, hash_including("first_name" => "Ada", "last_name" => "Byron", "email" => "ada@kodim.tech")).and_return(service)
    end

    context "when service succeeds (HTML)" do
      before { allow(service).to receive(:call).and_return(true) }

      it "redirects to admin_users_path" do
        patch :update, params: params
        expect(response).to redirect_to(admin_users_path)
      end
    end

    context "when service succeeds (Turbo Stream)" do
      before { allow(service).to receive(:call).and_return(true) }

      it "responds with turbo stream" do
        patch :update, params: params, as: :turbo_stream
        expect(response).to have_http_status(:ok)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      end
    end

    context "when service fails" do
      before { allow(service).to receive(:call).and_return(false) }

      it "renders :edit with 422" do
        patch :update, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    it "does not permit scope param" do
      allow(service).to receive(:call).and_return(true)
      patch :update, params: { id: "5", core_user: { first_name: "Ada", last_name: "Byron", email: "ada@kodim.tech", scope: "customer" } }
      expect(Admin::Users::Update).to have_received(:new).with(target_user, hash_excluding(:scope, "scope"))
    end

    context "when updating with password" do
      let(:service_with_password) { instance_double("Admin::Users::Update") }
      let(:params_with_password) { { id: "5", core_user: { first_name: "Ada", last_name: "Byron", email: "ada@kodim.tech", password: "newsecret123" } } }

      before do
        allow(Admin::Users::Update).to receive(:new).with(target_user, hash_including("password" => "newsecret123")).and_return(service_with_password)
        allow(service_with_password).to receive(:call).and_return(true)
      end

      it "permits password through unified permitted_params" do
        patch :update, params: params_with_password
        expect(Admin::Users::Update).to have_received(:new).with(target_user, hash_including("password" => "newsecret123"))
        expect(response).to redirect_to(admin_users_path)
      end
    end
  end

  describe "DELETE #destroy" do
    context "when revoking another admin" do
      let(:target_user) { instance_double("Core::User", id: 5) }
      let(:service)     { instance_double("Admin::Users::Revoke") }

      before do
        allow(Core::User).to receive(:find).with("5").and_return(target_user)
        allow(Admin::Users::Revoke).to receive(:new).with(target_user).and_return(service)
        allow(service).to receive(:call).and_return(true)
      end

      it "invokes Admin::Users::Revoke#call" do
        expect(service).to receive(:call).and_return(true)
        delete :destroy, params: { id: "5" }
      end

      it "redirects to admin_users_path" do
        delete :destroy, params: { id: "5" }
        expect(response).to redirect_to(admin_users_path)
      end
    end

    context "when attempting self-revoke" do
      let(:self_user) { instance_double("Core::User", id: 1) }

      before { allow(Core::User).to receive(:find).with("1").and_return(self_user) }

      it "returns 403" do
        delete :destroy, params: { id: "1" }
        expect(response).to have_http_status(:forbidden)
      end

      it "does not invoke Admin::Users::Revoke" do
        expect(Admin::Users::Revoke).not_to receive(:new)
        delete :destroy, params: { id: "1" }
      end
    end
  end
end
