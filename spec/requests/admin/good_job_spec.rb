# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Admin GoodJob dashboard', type: :request do
  describe 'GET /admin/good_job' do
    context 'without credentials' do
      it 'returns 401 Unauthorized' do
        get '/admin/good_job'
        expect(response).to have_http_status(:unauthorized)
        expect(response.headers['WWW-Authenticate']).to match(/Basic/)
      end
    end

    context 'with wrong credentials' do
      before do
        allow(Rails.application.credentials).to receive(:dig).with(:good_job, :username).and_return('admin')
        allow(Rails.application.credentials).to receive(:dig).with(:good_job, :password).and_return('correct-pw')
      end

      it 'returns 401 Unauthorized' do
        get '/admin/good_job', headers: { 'HTTP_AUTHORIZATION' => ActionController::HttpAuthentication::Basic.encode_credentials('admin', 'wrong-pw') }
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context 'with correct credentials' do
      before do
        allow(Rails.application.credentials).to receive(:dig).with(:good_job, :username).and_return('admin')
        allow(Rails.application.credentials).to receive(:dig).with(:good_job, :password).and_return('correct-pw')
      end

      it 'returns 200 OK' do
        get '/admin/good_job', headers: { 'HTTP_AUTHORIZATION' => ActionController::HttpAuthentication::Basic.encode_credentials('admin', 'correct-pw') }
        while response.redirect?
          get response.headers['Location'], headers: { 'HTTP_AUTHORIZATION' => ActionController::HttpAuthentication::Basic.encode_credentials('admin', 'correct-pw') }
        end
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
