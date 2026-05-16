# frozen_string_literal: true

module Ui
  class DatatableComponent < ViewComponent::Base
    Column = Data.define(:key, :label, :type, :options) do
      def initialize(key:, label:, type: :text, options: {}) = super
    end

    def initialize(collection:, columns:, pagy: nil, search_form: nil,
                   title: nil, count_label: "records", new_path: nil, new_label: "Nuevo",
                   new_data: {}, edit_data: {},
                   role_filter: nil, status_filter: nil, rows_options: [ 5, 10, 25, 50 ], rows_param: :limit)
      @collection  = collection
      @columns     = columns
      @pagy        = pagy
      @search_form = search_form
      @title       = title
      @count_label = count_label
      @new_path    = new_path
      @new_label   = new_label
      @new_data    = new_data
      @edit_data   = edit_data
      @role_filter = role_filter
      @status_filter = status_filter
      @rows_options = rows_options
      @rows_param = rows_param
    end

    private

    attr_reader :collection, :columns, :pagy, :search_form, :title, :count_label, :new_path, :new_label,
                :new_data, :edit_data, :role_filter, :status_filter, :rows_options, :rows_param

    def paginated?   = pagy.present?
    def searchable?  = search_form.present?
    def new_button?  = new_path.present?
    def role_filter? = role_filter.present?
    def status_filter? = status_filter.present?

    def render_cell(row, column)
      value = column.key == :self ? row : row.public_send(column.key)
      case column.type
      when :id_badge             then render_id_badge(value)
      when :avatar_with_subtitle then render_avatar_with_subtitle(row)
      when :role_badge           then render_role_badge(value)
      when :status_badge         then render_status_badge(value)
      when :actions              then render_actions(row, column.options)
      else                            helpers.content_tag(:span, value)
      end
    end

    def render_id_badge(value)
      helpers.content_tag(:span, format("USR_%04d", value), class: "ui-datatable__id-badge")
    end

    def render_avatar_with_subtitle(user)
      name = "#{user.first_name} #{user.last_name}".strip
      initials = [ user.first_name&.first, user.last_name&.first ].compact.join.upcase
      bg_color = avatar_color_for(name)

      helpers.content_tag(:div, class: "ui-datatable__avatar-cell") do
        helpers.content_tag(:div, class: "ui-datatable__avatar", style: "background-color: #{bg_color}") do
          initials
        end +
        helpers.content_tag(:div, class: "ui-datatable__avatar-info") do
          helpers.content_tag(:span, name, class: "ui-datatable__avatar-name") +
          helpers.content_tag(:span, user.email, class: "ui-datatable__avatar-subtitle")
        end
      end
    end

    def render_role_badge(scope)
      helpers.content_tag(:span, scope.to_s.humanize, class: "ui-datatable__role-badge ui-datatable__role-badge--#{scope}")
    end

    def render_status_badge(status)
      helpers.content_tag(:span, class: "ui-datatable__status-badge ui-datatable__status-badge--#{status}") do
        helpers.content_tag(:span, "", class: "ui-datatable__status-dot") +
        status.to_s.humanize
      end
    end

    def render_actions(row, opts)
      actions = []

      if opts[:edit_path]
        data = opts[:edit_data]&.call(row) || {}
        actions << helpers.link_to("Editar", opts[:edit_path].call(row), class: "ui-datatable__action-btn ui-datatable__action-btn--secondary", data: data)
      end

      if opts[:delete_path]
        if opts[:delete_disabled]&.call(row)
          actions << helpers.content_tag(:span, "Revocar acceso", class: "ui-datatable__action-btn ui-datatable__action-btn--disabled", "aria-disabled": true)
        else
          actions << helpers.link_to("Revocar acceso",
                                     opts[:delete_path].call(row),
                                     data: { turbo_method: :delete, turbo_confirm: "¿Estás seguro de revocar el acceso a este usuario?" },
                                     class: "ui-datatable__action-btn ui-datatable__action-btn--danger")
        end
      end

      return if actions.empty?

      helpers.content_tag(:details,
                          class: "ui-datatable__actions",
                          data: { datatable_target: "actionMenu", action: "toggle->datatable#closeOtherMenus" }) do
        helpers.content_tag(:summary, "...", class: "ui-datatable__action-menu-btn", "aria-label": "Acciones") +
          helpers.content_tag(:div, helpers.safe_join(actions), class: "ui-datatable__action-menu")
      end
    end

    def result_range_label
      total = pagy&.count || collection.size
      return "0 of 0" if total.zero?

      first = pagy.respond_to?(:offset) ? pagy.offset + 1 : 1
      last = [ first + collection.size - 1, total ].min

      "#{first}-#{last} of #{total}"
    end

    def total_count
      pagy&.count || collection.size
    end

    def rows_value
      return pagy.limit if pagy.respond_to?(:limit)

      rows_options.first
    end

    def avatar_color_for(name)
      colors = %w[#B9DBFF #C7E0FF #B7D5FA #D1E7FF #BED8F7 #C9E2FF #AFCDF4]
      colors[name.to_s.hash.abs % colors.size]
    end
  end
end
