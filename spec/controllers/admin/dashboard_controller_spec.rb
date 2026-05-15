# frozen_string_literal: true

require "rails_helper"

RSpec.describe Admin::DashboardController, type: :controller do
  let(:user) { instance_double("Core::User", admin?: true) }

  let(:metrics) do
    instance_double(
      "Admin::Dashboard::LoadMetrics::Result",
      kpis: [],
      revenue_by_product: [],
      recent_subscriptions: [],
      nav_badges: instance_double("Admin::Dashboard::LoadMetrics::NavBadges", users: 3, customers: 1, payments: 0)
    )
  end
  let(:service) { instance_double("Admin::Dashboard::LoadMetrics") }

  before do
    allow(controller).to receive(:current_user).and_return(user)
    allow(controller).to receive(:require_login)
    allow(Admin::Dashboard::LoadMetrics).to receive(:new).and_return(service)
    allow(service).to receive(:call).and_return(metrics)
  end

  describe "GET #index" do
    it "returns 200" do
      get :index
      expect(response).to have_http_status(:ok)
    end

    it "invokes Admin::Dashboard::LoadMetrics#call" do
      expect(service).to receive(:call).and_return(metrics)
      get :index
    end

    it "assigns @metrics" do
      get :index
      expect(controller.instance_variable_get(:@metrics)).to eq(metrics)
    end

    it "returns html" do
      get :index
      expect(response.content_type).to eq("text/html; charset=utf-8")
    end
  end
end
