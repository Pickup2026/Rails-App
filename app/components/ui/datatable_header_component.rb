# frozen_string_literal: true

module Ui
  class DatatableHeaderComponent < ViewComponent::Base
    def initialize(title:, total_count:, count_label:,
                   filters: [], search_form: nil, search_field: nil,
                   new_path: nil, new_label: "Nuevo", new_data: {})
      @title        = title
      @total_count  = total_count
      @count_label  = count_label
      @filters      = filters
      @search_form  = search_form
      @search_field = search_field
      @new_path     = new_path
      @new_label    = new_label
      @new_data     = new_data
    end

    private

    attr_reader :title, :total_count, :count_label, :filters,
                :search_form, :search_field, :new_path, :new_label, :new_data

    def searchable? = search_form.present?
    def new_button? = new_path.present?
  end
end
