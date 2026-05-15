# Model Conventions

1. **Namespace + prefix** — every AR namespace module defines `self.table_name_prefix`. Example: `Core.table_name_prefix = "core_"`.
2. **Heritage** — always inherit from `ApplicationRecord`.
3. **Tenant scoping** — any model that belongs to a tenant must call `acts_as_tenant :tenant` (or with `class_name:` if namespaced).
4. **AASM for states** — use AASM for any status/state field that has transitions. Never use raw enums for lifecycle states.
5. **Enum syntax** — `enum :field, { val: 0 }` (Rails 7+ syntax).
6. **Annotations** — run `bin/rails annotaterb:models:update` after any schema change.
7. **Scopes** — prefer `scope :active, -> { where(active: true) }` over `def self.active` unless the query is complex.
8. **Validations** — do not duplicate DB `NOT NULL` constraints unless the user-facing error message matters.
9. **Factories** — every AR model has a namespaced factory in `spec/factories/<namespace>/<model>.rb` with explicit `class:`.
