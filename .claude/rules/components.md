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
- `Authentication::LoginCardComponent` — simple wrapper, no logic.
