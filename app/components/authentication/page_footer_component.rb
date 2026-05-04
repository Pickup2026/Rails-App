module Authentication
  class PageFooterComponent < ViewComponent::Base
    def initialize(mobile: false)
      @mobile = mobile
    end

    private

    attr_reader :mobile
  end
end
