module Ui
  class FormFieldComponent < ViewComponent::Base
    renders_one :trailing_slot

    def initialize(label:, icon:, error: nil, hint: nil, field_id: nil)
      @label = label
      @icon_name = icon
      @error = error
      @hint = hint
      @field_id = field_id
    end

    private

    attr_reader :label, :icon_name, :error, :hint, :field_id
  end
end
