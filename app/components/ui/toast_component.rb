module Ui
  class ToastComponent < ViewComponent::Base
    VARIANTS = %w[danger success warning].freeze

    def initialize(message:, variant: "danger")
      @message = message
      @variant = VARIANTS.include?(variant.to_s) ? variant.to_s : "danger"
    end

    private

    attr_reader :message, :variant

    def color_var = "--#{variant}"

    def icon_name
      case variant
      when "success" then "circle-check"
      when "warning" then "triangle-alert"
      else "circle-x"
      end
    end
  end
end
