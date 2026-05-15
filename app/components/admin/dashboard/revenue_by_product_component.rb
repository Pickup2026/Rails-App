module Admin
  module Dashboard
    class RevenueByProductComponent < ViewComponent::Base
      def initialize(rows:)
        @rows = rows
      end

      private

      attr_reader :rows
    end
  end
end
