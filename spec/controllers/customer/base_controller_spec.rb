# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Customer::BaseController, type: :controller do
  # Subclase anónima con acción index para poder rutear
  controller do
    def index
      render plain: 'ok'
    end
  end

  let(:tenant) { instance_double('Core::Tenant', id: 1) }
  let(:user)   { instance_double('Core::User', primary_tenant: tenant) }

  before do
    allow(controller).to receive(:current_user).and_return(user)
    allow(controller).to receive(:require_login)
  end

  describe '#set_tenant_from_user' do
    context 'cuando el usuario tiene tenant' do
      it 'llama set_current_tenant con el tenant' do
        expect(controller).to receive(:set_current_tenant).with(tenant)
        get :index
      end

      it 'retorna 200' do
        allow(controller).to receive(:set_current_tenant)
        get :index
        expect(response).to have_http_status(:ok)
      end
    end

    context 'cuando primary_tenant es nil' do
      before { allow(user).to receive(:primary_tenant).and_return(nil) }

      it 'redirige a root_path' do
        get :index
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe '#current_tenant' do
    it 'retorna ActsAsTenant.current_tenant' do
      allow(controller).to receive(:set_current_tenant)
      allow(ActsAsTenant).to receive(:current_tenant).and_return(tenant)

      get :index

      expect(controller.send(:current_tenant)).to eq(tenant)
    end
  end
end
