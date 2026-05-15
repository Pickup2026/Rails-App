# Factory Conventions

1. **Path** — `spec/factories/<namespace>/<model_plural>.rb`. Example: `spec/factories/core/users.rb`.
2. **Factory name** — `<namespace>_<model>` in snake_case. Example: `:core_user`, `:core_tenant`.
3. **Explicit class** — always pass `class: 'Namespace::Model'` for namespaced models.
4. **Associations** — use `association :tenant` or `association(:core_tenant)`. Do not hard-call `create` inside factory definitions for tenant-scoped models.
5. **Sequences** — for unique fields: `sequence(:email) { |n| "user#{n}@test.com" }`.
6. **Traits for AASM states** — `trait :inactive { aasm_state { 'inactive' } }`.
7. **No create in service/controller specs** — use `instance_double` or `build_stubbed`.
8. **Create allowed in** — model specs with complex validations, system specs (full integration).
9. **Avoid callbacks** — do not use `after(:create)` unless impossible without it.

| Spec type | DB insert? | Preferred helper |
|-----------|------------|-----------------|
| Model | Yes (when needed) | `build`, `create` |
| Service | **No** | `instance_double`, `build_stubbed` |
| Controller | **No** | `instance_double` |
| System | Yes | `create` |
| Component | Usually no | `build_stubbed` |
