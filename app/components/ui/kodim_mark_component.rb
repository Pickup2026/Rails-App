module Ui
  class KodimMarkComponent < ViewComponent::Base
    def initialize(size: 36, radius: 10)
      @size = size
      @radius = radius
    end

    private

    attr_reader :size, :radius
  end
end
