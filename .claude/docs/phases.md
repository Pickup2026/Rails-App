# Phases

## Foundation (Phase 1) — COMPLETE

### Models
- `Core::Tenant` — tenant root entity
- `Core::User` — Sorcery auth, admin/customer scopes
- `Core::TenantUser` — tenant-scoped join model

### Controllers
- `ApplicationController`
- `Admin::BaseController`, `Admin::DashboardController`
- `Customer::BaseController`, `Customer::DashboardController`
- `Authentication::SessionsController`

### Services
- `Authentication::Login`
- `Admin::Dashboard::LoadMetrics`

### ViewComponents
- `Authentication::LoginCardComponent`, `PageFooterComponent`
- `Ui::DividerComponent`, `FormFieldComponent`, `PickupMarkComponent`, `PrimaryButtonComponent`, `ToastComponent`
- `Admin::Dashboard::KpiCardComponent`, `RecentSubscriptionsTableComponent`, `RevenueByProductComponent`
- `Admin::Layout::HeaderComponent`, `NavComponent`, `ThemeToggleComponent`, `UserMenuComponent`

### Routes
```
root → authentication/sessions#new
/admin     → GoodJob engine + dashboard#index
/customer  → dashboard#index
/authentication → session (new/create/destroy)
```

### Jobs
- `Infrastructure::PingJob` (GoodJob test)

## Phase 2 — In progress

Planned work (from CLAUDE.md and roadmap):
- Multi-tenancy hardening and tenant onboarding flow
- Core billing/subscription scaffolding
- Admin management screens for tenants and users

## DO NOT build yet

| Item | Why | When |
|------|-----|------|
| `Kathy::` namespace | WhatsApp agent module | Phase 3 |
| `Kalendar::` namespace | Calendar module | Phase 4 |
| `apartment` gem | Rejected — `acts_as_tenant` is the strategy | Never |
| Devise | Rejected — Sorcery is the auth gem | Never |
| React / Vite | Rejected — Hotwire + Tailwind only | Never |
| Solid Queue | Rejected — GoodJob is the Active Job adapter | Never |
| Subdomain strategy | Rejected — tenant comes from authenticated user | Never |

## Architecture decisions taken

- **Auth:** Sorcery core (not Devise) — `authenticates_with_sorcery!` in `Core::User`.
- **Multi-tenancy:** `acts_as_tenant` with tenant from `current_user.primary_tenant` — no subdomain, no `apartment`.
- **Frontend:** Hotwire (Turbo + Stimulus) + Tailwind CSS v4 + esbuild — no React, no Vite.
- **Background jobs:** GoodJob via Active Job — no Solid Queue.
- **UI components:** ViewComponent for reusable logic-heavy UI, partials for simple markup.
- **Pagination:** Pagy (`include Pagy::Method` in `ApplicationController`).
- **Service result structs:** `Data.define` for composite returns (e.g. `Admin::Dashboard::LoadMetrics::Result`).
- **Admin is cross-tenant:** `Admin::BaseController` does not set a tenant.
- **Customer is tenant-scoped:** `Customer::BaseController` sets tenant from user.
- **Search:** Ransack with `:query` param (not default `:q`).
- **State machines:** AASM for any state/status field with transitions.
- **Migrations:** `strong_migrations` enforced with 10s lock timeout, 1h statement timeout.
