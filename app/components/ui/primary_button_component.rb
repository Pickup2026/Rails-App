module Ui
  class PrimaryButtonComponent < ViewComponent::Base
    def initialize(label:, loading_label: nil, type: "submit", loading: false, disabled: false)
      @label = label
      @loading_label = loading_label || "#{label}…"
      @type = type
      @loading = loading
      @disabled = disabled
    end

    private

    attr_reader :label, :loading_label, :type, :loading, :disabled
  end
end
