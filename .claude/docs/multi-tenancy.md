# Multi-tenancy

## Gem

`acts_as_tenant` (`~> 1.0.1`) — **not** `apartment`, **not** subdomain strategy.

Why `acts_as_tenant`:
- Shared schema, single database.
- Tenant comes from the authenticated user, not the host/header.
- Simplest operational model for our scale.

## Tenant scoping today

### Models

Only `Core::TenantUser` is tenant-scoped:

```ruby
class Core::TenantUser < ApplicationRecord
  acts_as_tenant :tenant, class_name: "Core::Tenant"
end
```

`Core::Tenant` and `Core::User` are **not** scoped — they live above the tenant boundary.

### Request flow

1. `Customer::BaseController` calls `set_current_tenant_through_filter`.
2. `before_action :set_tenant_from_user` runs after `require_login`.
3. `set_tenant_from_user` reads `current_user.primary_tenant` (first tenant in the `has_many :tenants` relation).
4. If `tenant.nil?`, redirects to `root_path`.
5. Otherwise calls `set_current_tenant(tenant)`.
6. From that point on, all queries on tenant-scoped models are automatically filtered by `tenant_id`.

```ruby
# app/controllers/customer/base_controller.rb
def set_tenant_from_user
  tenant = current_user.primary_tenant
  redirect_to root_path and return if tenant.nil?

  set_current_tenant(tenant)
end
```

### Admin is cross-tenant

`Admin::BaseController` does **not** call `set_tenant_from_user`. The admin dashboard is intentionally cross-tenant.

## Helper

`Customer::BaseController` exposes `current_tenant` as a helper method:

```ruby
helper_method :current_tenant

def current_tenant
  ActsAsTenant.current_tenant
end
```

## Testing conventions

### Set tenant for a block

```ruby
ActsAsTenant.with_tenant(tenant) do
  # queries inside here are scoped
end
```

### Set tenant in a before hook

```ruby
before { ActsAsTenant.current_tenant = tenant }
```

### What to pass as tenant

- **Model specs** — `create(:core_tenant)` if validations depend on tenant.
- **Service/controller specs** — prefer `instance_double('Core::Tenant', id: 1)`; no DB inserts.
- **System specs** — `create(:core_tenant)` and assign to user.

## Rule

Every ActiveRecord model that belongs to a tenant **must** declare:

```ruby
acts_as_tenant :tenant
```

(Or `acts_as_tenant :tenant, class_name: "Core::Tenant"` if the association class is namespaced.)
