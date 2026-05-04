module Ui
  class DividerComponent < ViewComponent::Base
    def initialize(label: "o continuar con")
      @label = label
    end

    private

    attr_reader :label
  end
end
