# Architecture

Foundation snapshot — accurate as of codebase close.

## Request flow

```
Request → Router → Controller → Service → Model → PostgreSQL
                       ↓            ↓
                   ViewComponent  Data.define structs
```

## Active namespaces

| Namespace | Table prefix | Type | Status | Notes |
|-----------|-------------|------|--------|-------|
| `Core::` | `core_` | Models + some controllers | Active | Tenant, user, auth, join |
| `Admin::` | — | Controllers + views | Active | Internal panel `/admin` |
| `Customer::` | — | Controllers + views | Active | Tenant-scoped panel `/customer` |
| `Authentication::` | — | Controllers + views | Active | Sorcery sessions |
| `Ui::` | — | ViewComponents | Active | Shared UI primitives |

## Planned namespaces (not yet created)

| Namespace | Table prefix | Type | When |
|-----------|-------------|------|------|
| `Kathy::` | `kathy_` | Models + services + controllers | Phase 3 — WhatsApp agent |
| `Kalendar::` | `kalendar_` | Models + controllers | Phase 4 — Calendar module |

## Table name prefix convention

Every namespace module that contains ActiveRecord models must define `self.table_name_prefix`:

```ruby
# app/models/core.rb
module Core
  def self.table_name_prefix
    "core_"
  end
end
```

This produces tables like `core_users`, `core_tenants`, `core_tenant_users`.

Controllers-only namespaces (`Admin::`, `Customer::`, `Authentication::`) do **not** define a table prefix because they have no models.

## Directory tree (app/ — 2 levels)

```
app/
├── agents/           # (empty) — RubyLLM agents
├── assets/
├── components/
│   ├── admin/dashboard/
│   ├── admin/layout/
│   ├── authentication/
│   └── ui/
├── controllers/
│   ├── admin/
│   ├── authentication/
│   └── customer/
├── helpers/
├── jobs/
│   └── infrastructure/
├── models/
│   └── core/
├── prompts/          # (empty) — RubyLLM prompts
├── schemas/          # (empty) — JSON schemas for LLM outputs
├── services/
│   ├── admin/dashboard/
│   └── authentication/
├── tools/            # (empty) — RubyLLM tools
└── views/
```

## ActiveRecord models

| Class | Table | Tenant-scoped? | Notes |
|-------|-------|----------------|-------|
| `Core::Tenant` | `core_tenants` | No | Root tenant entity; `enum :industry`, `enum :status` |
| `Core::User` | `core_users` | No | Auth via Sorcery; `enum :scope` (`admin`/`customer`) |
| `Core::TenantUser` | `core_tenant_users` | **Yes** | Join model; `acts_as_tenant :tenant`, `enum :role` |

## Controllers

| Controller | Inherits from | Guards | Layout | Notes |
|------------|---------------|--------|--------|-------|
| `ApplicationController` | `ActionController::Base` | — | default | Includes `Pagy::Method` |
| `Admin::BaseController` | `ApplicationController` | `require_login` + `require_admin_scope` | `admin` | Cross-tenant by design |
| `Admin::DashboardController` | `Admin::BaseController` | inherited | `admin` | `index` only; calls `Admin::Dashboard::LoadMetrics` |
| `Customer::BaseController` | `ApplicationController` | `require_login` + `set_tenant_from_user` | default | Sets tenant from user |
| `Customer::DashboardController` | `Customer::BaseController` | inherited | default | `index` only |
| `Authentication::SessionsController` | `ApplicationController` | `skip_before_action :require_login` | `authentication` | `new`/`create`/`destroy` |

## Services

| Service | Returns | Notes |
|---------|---------|-------|
| `Authentication::Login` | `Core::User` or `nil` | Wraps `Core::User.authenticate(email, password)` |
| `Admin::Dashboard::LoadMetrics` | `Result` (Data.define) | Mock KPIs and subscription data for admin dashboard |

## ViewComponents

| Namespace | Components |
|-----------|------------|
| `Authentication::` | `LoginCardComponent`, `PageFooterComponent` |
| `Ui::` | `DividerComponent`, `FormFieldComponent`, `PickupMarkComponent`, `ModalComponent`, `PrimaryButtonComponent`, `ToastComponent`, `DatatableComponent` |
| `Admin::Dashboard::` | `KpiCardComponent`, `RecentSubscriptionsTableComponent`, `RevenueByProductComponent` |
| `Admin::Layout::` | `HeaderComponent`, `NavComponent`, `ThemeToggleComponent`, `UserMenuComponent` |

## Jobs

| Job | Description |
|-----|-------------|
| `Infrastructure::PingJob` | GoodJob test job; increments a class-level counter |

## Routes

```
root → authentication/sessions#new
/admin     → GoodJob engine + dashboard#index
/customer  → dashboard#index
/authentication → session (new/create/destroy)
```
