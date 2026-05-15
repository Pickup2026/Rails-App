# Conventions

## ViewComponent vs Partials

### Use ViewComponent when:
- UI is reusable across multiple views.
- There is presentation logic (conditionals, helpers, computed CSS classes, SVG generation).
- State or configuration is passed via initializer parameters.

### Use partial when:
- Markup is a simple fragment with no Ruby logic between tags.
- It is only used in one or two places and has no behavior.

### File structure

```
app/components/namespace/name_component.rb
app/components/namespace/name_component.html.erb
```

### Render

```erb
<%= render Admin::Dashboard::KpiCardComponent.new(kpi: kpi, featured: true) %>
```

### Existing namespaces and components

| Namespace | Components |
|-----------|------------|
| `Authentication::` | `LoginCardComponent`, `PageFooterComponent` |
| `Ui::` | `DividerComponent`, `FormFieldComponent`, `KodimMarkComponent`, `PrimaryButtonComponent`, `ToastComponent` |
| `Admin::Dashboard::` | `KpiCardComponent`, `RecentSubscriptionsTableComponent`, `RevenueByProductComponent` |
| `Admin::Layout::` | `HeaderComponent`, `NavComponent`, `ThemeToggleComponent`, `UserMenuComponent` |

## Services

- **Location:** `app/services/<namespace>/<verb>_<noun>.rb`
- **Naming:** verb + noun **without** "Service" suffix — `Login`, `LoadMetrics`, `CreateBooking`
- **Interface:** expose **only** `#call` — no extra public methods
- **No DB inserts:** receive already-persisted objects as arguments
- **Dependencies:** inject via constructor arguments, do not instantiate collaborators inside `#call`
- **Return values:** be consistent — `true`/`false`, an AR object, a `Data.define` struct, or raise on error
- **Structs:** use `Data.define` for composite results (see `Admin::Dashboard::LoadMetrics`)

## Controllers

- **Thin controllers** — parse params, call service, respond.
- **Inheritance:** always inherit from the namespace `BaseController` (`Admin::BaseController`, `Customer::BaseController`).
- **No business logic** in controllers.

## Jobs

- **Adapter:** GoodJob — **not** Solid Queue, **not** Sidekiq.
- **Location:** `app/jobs/<namespace>/<name>_job.rb`
- **Naming:** `<Namespace>::<Noun>Job`
- **Rule:** `perform` receives IDs (Integer), never full AR objects — re-query inside the job.
- **Enqueue from services**, not controllers.
- **Idempotency:** jobs must be safe to retry.

## Naming conventions

| Layer | Pattern | Example |
|-------|---------|---------|
| Model | singular PascalCase, namespaced | `Core::User`, `Core::Tenant` |
| Table | snake_case with namespace prefix | `core_users`, `core_tenants` |
| Controller | plural resource (or `DashboardController` exception), namespaced | `Admin::DashboardController` |
| Service | verb + noun, no "Service" suffix | `Authentication::Login`, `Admin::Dashboard::LoadMetrics` |
| Component | noun + `Component` suffix | `KpiCardComponent`, `LoginCardComponent` |
| Job | noun + `Job` suffix, namespaced | `Infrastructure::PingJob` |

## Turbo / Stimulus

- Turbo is installed via Hotwire.
- There are no custom Stimulus controllers yet — only the default `hello_controller.js`.
- When adding a controller: place it in `app/javascript/controllers/<name>_controller.js` and run `bin/rails stimulus:manifest:update`.
