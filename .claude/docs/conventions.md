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
| `Ui::` | `DividerComponent`, `FormFieldComponent`, `PickupMarkComponent`, `PrimaryButtonComponent`, `ToastComponent` |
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

## Pagination

- Pagy defaults live in `config/initializers/pagy.rb`.
- Default page size is `Pagy::OPTIONS[:limit] = 25`.
- Client-requested page size is clamped by `Pagy::OPTIONS[:max_limit] = 50`.
- Datatable row selectors should offer `[5, 10, 25, 50]`.
- Do not add per-controller helpers like `rows_limit`; call `pagy(relation)` and let Pagy resolve `params[:limit]`.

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
- Stimulus controllers live in `app/javascript/controllers/<namespace>/<name>_controller.js`.
- After adding a controller, run `bin/rails stimulus:manifest:update`.

### Turbo Dialog Modals (admin panel)

Admin modals use a single `<%= turbo_frame_tag :modal %>` in the layout. Pattern:

1. **Layout** provides the empty `turbo_frame_tag :modal` frame.
2. **Links** use `data-turbo-frame="modal"` to load `new`/`edit` actions into the modal frame.
3. **Controllers** guard modal-only actions with `before_action :ensure_modal_frame_request` (redirects if not a Turbo Frame request).
4. **Views** (`new.html.erb` / `edit.html.erb`) render `<%= turbo_frame_tag :modal %>` wrapping `Ui::ModalComponent`.
5. **Stimulus `modal_controller`** on `<dialog>`: `connect()` calls `showModal()`, `closeOnBackdrop` closes dialog, `close` closes dialog and clears the modal frame.
6. **Success** responses use Turbo Stream (`create.turbo_stream.erb` / `update.turbo_stream.erb`): update modal frame to `""` and call `turbo_stream.refresh request_id: nil` so `index` reloads the listing.
7. **Failure** responses render `new`/`edit` with status 422 — the modal stays open with errors.

No per-row pre-rendered modals. No `params[:modal]` branching. No `@new_user_modal_open` / `@edit_user_modal_open` ivars. Do not load index collections or listing helpers from `create`/`update` just to render tables; mutation actions mutate and respond, while `index` prepares the listing.
