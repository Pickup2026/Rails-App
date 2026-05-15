# frozen_string_literal: true

module Admin
  class DashboardController < Admin::BaseController
    def index
      @metrics = Admin::Dashboard::LoadMetrics.new.call
      @pagy = Pagy::Offset.new(count: @metrics.recent_subscriptions.size, limit: 10)
      @recent = @metrics.recent_subscriptions
    end
  end
end
