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
    <%= render "form", user: @user, modal: true %>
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
