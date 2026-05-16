# frozen_string_literal: true

module Ui
  class ModalComponent < ViewComponent::Base
    def initialize(title:, description: nil, icon: nil, id: nil)
      @title = title
      @description = description
      @icon = icon
      @id = id
    end

    private

    attr_reader :title, :description, :icon, :id
  end
end
