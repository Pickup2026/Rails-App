# ViewComponent Conventions

1. **When to use ViewComponent** — UI reusable with presentation logic (conditionals, helpers, computed classes, SVG).
2. **When to use partial** — markup simple with no Ruby logic between tags.
3. **File structure** — `app/components/<namespace>/<name>_component.rb` + `.html.erb` in the same directory.
4. **Render** — `render Namespace::NameComponent.new(attr: val)`.
5. **Naming** — descriptive noun + `Component` suffix (`KpiCardComponent`, `LoginCardComponent`).
6. **Namespace** — match the controller namespace that uses the component (`Admin::Dashboard::`, `Authentication::`).
7. **Specs** — `spec/components/<namespace>/<name>_component_spec.rb`, `type: :component`, `render_inline`.
8. **Props** — declare with `attr_reader` in `initialize`; do not use instance variables directly in the ERB template.

Examples from the repo:
- `Admin::Dashboard::KpiCardComponent` — SVG sparklines, conditional CSS classes.
- `Ui::FormFieldComponent` — `renders_one :trailing_slot`, parameterized label/icon/error/hint.
- `Ui::ModalComponent` — `<dialog>` with Stimulus `modal_controller`; opens on Turbo Frame load via `connect()`.
- `Ui::DatatableComponent` — search, pagination, role filter, action links with `data-turbo-frame="modal"`.
- `Authentication::LoginCardComponent` — simple wrapper, no logic.

## ModalComponent usage pattern

```erb
<%# In new/edit view rendering into the modal turbo frame %>
<%= turbo_frame_tag :modal do %>
  <%= render Ui::ModalComponent.new(title: "Title", description: "Desc", icon: "user") do %>
    <%= render "form", resource: @resource %>
  <% end %>
<% end %>
```

Key rules:
- `Ui::ModalComponent` receives `title`, `description`, `icon`, and optional `id`. No `open:` parameter — Stimulus opens on `connect()`.
- The `<dialog>` element has `data-controller="modal"` and `data-action="click->modal#closeOnBackdrop"`.
- Cancel buttons use `data-action="modal#close"`.
- Links that open modals use `data-turbo-frame="modal"`.
- Controller guards with `before_action :ensure_modal_frame_request` to redirect non-frame requests.
- Turbo Stream success templates clear the modal frame and call `turbo_stream.refresh request_id: nil`; `index` reloads listing data.

## Admin modal form CSS classes

All admin modal forms use **shared** CSS classes from `app/assets/stylesheets/components/admin/modal_form.css`. Never create resource-specific modal form CSS.

| Class | Purpose |
|-------|---------|
| `admin-modal-form` | Form wrapper — sets flex column, resets margin/gap |
| `admin-modal-form__fields` | 2-column grid container with padding |
| `admin-modal-form__field` | Individual field wrapper (label + control) |
| `admin-modal-form__field--full` | Full-width field spanning both columns |
| `admin-modal-form__field--half` | Half-width field (single column) |
| `admin-modal-form__field--check` | Checkbox + label row |
| `admin-modal-form__errors` | Error messages container |
| `admin-modal-form__actions` | Footer bar with action buttons |
| `admin-modal-form__btn` | Base button style |
| `admin-modal-form__btn--primary` | Primary action button (accent color) |
| `admin-modal-form__btn--secondary` | Secondary/cancel button (bordered) |

Example form partial:

```erb
<%= form_with model: item, url: path, class: "admin-modal-form" do |f| %>
  <% if item.errors.any? %>
    <div class="admin-modal-form__errors">
      <ul>
        <% item.errors.full_messages.each do |msg| %>
          <li><%= msg %></li>
        <% end %>
      </ul>
    </div>
  <% end %>

  <div class="admin-modal-form__fields">
    <div class="admin-modal-form__field admin-modal-form__field--full">
      <%= f.label :name, "Nombre" %>
      <%= f.text_field :name %>
    </div>

    <div class="admin-modal-form__field admin-modal-form__field--half">
      <%= f.label :category, "Categoría" %>
      <%= f.select :category, options %>
    </div>

    <div class="admin-modal-form__field admin-modal-form__field--check">
      <%= f.check_box :active %>
      <%= f.label :active, "Activo" %>
    </div>
  </div>

  <div class="admin-modal-form__actions">
    <%= f.submit "Guardar", class: "admin-modal-form__btn admin-modal-form__btn--primary" %>
    <button type="button" class="admin-modal-form__btn admin-modal-form__btn--secondary" data-action="modal#close">Cancelar</button>
  </div>
<% end %>
```

The `modal:` local on form partials is deprecated — use `admin-modal-form` classes directly since they are modal-specific by design. For non-modal page forms, create a page-specific CSS class.
