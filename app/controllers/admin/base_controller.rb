# frozen_string_literal: true

module Admin
  class BaseController < ApplicationController
    layout "admin"

    before_action :require_login
    before_action :require_admin_scope

    private

    def require_admin_scope
      redirect_to root_path unless current_user.admin?
    end
  end
end
