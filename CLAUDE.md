# CLAUDE.md

Guidance for Claude Code (claude.ai/code) working in this repo.

## Stack

- **Ruby** 4.0.2 / **Rails** 8.1.3 / **Node** 22.22.0
- **Database**: PostgreSQL
- **Frontend**: Hotwire (Turbo + Stimulus), Tailwind CSS v4, esbuild
- **LLM**: RubyLLM gem — tools in `app/tools/`, agents in `app/agents/`, prompts in `app/prompts/`, schemas in `app/schemas/`
- **Auth**: Sorcery (`gem 'sorcery', '0.18.0'` — instalado). `authenticates_with_sorcery!` en `Core::User`. `require_login` disponible via `before_action` en controllers.
- **Multitenancy**: `acts_as_tenant` — tenant resolved from authenticated user's associated tenant
- **Email**: Resend (configured as ActionMailer delivery method)
- **State machine**: AASM
- **Env vars**: Doppler
- **Deploy**: Hetzner

## Commands

```bash
bin/dev          # Start dev server (Rails + esbuild + Tailwind via Procfile.dev)
bin/rails s      # Rails only
bin/ci           # Full local CI: setup, rubocop, importmap audit, brakeman

bin/rspec                          # All specs
bin/rspec spec/models/             # Single folder
bin/rspec spec/models/core/tenant_spec.rb  # Single file

bin/rubocop                        # Lint
bin/rubocop -a                     # Auto-fix
bin/brakeman --quiet --no-pager    # Security scan

bin/rails db:migrate               # Run migrations
bin/rails db:schema:load           # Load schema (faster than migrate from scratch)
bin/rails annotaterb:models:update # Re-annotate models after schema change
```

## Architecture

### Namespaces

Models organized by domain namespace with matching table prefixes:

| Namespace | Table prefix | Status |
|-----------|-------------|--------|
| `Core::` | `core_` | Active — tenant, user, auth |
| `Kalendar::` | `kalendar_` | Planned |

Each namespace module defines `self.table_name_prefix`. Example: `app/models/core.rb`.

### Multi-tenancy

`acts_as_tenant` scopes all queries. Tenant set from authenticated user — not subdomain or request headers. Every tenant-scoped model must call `acts_as_tenant :tenant` (or appropriate association name).

### LLM / AI Agent

RubyLLM powers AI layer. Conventions:

- `app/tools/` — RubyLLM tool classes (one tool per file)
- `app/agents/` — Agent orchestration classes
- `app/prompts/` — Prompt templates
- `app/schemas/` — JSON schemas for structured outputs

### WhatsApp Integration

Uses Meta official API. Webhook not yet implemented. When building, add under `app/controllers/webhooks/`.

## Key Conventions

### Migrations

`strong_migrations` enforced. `start_after` set to latest migration timestamp — new migrations must be safe by default. Lock timeout: 10s, statement timeout: 1h, auto-analyze enabled.

### Search

Ransack search key is `:query` (not default `:q`) — configured in `config/initializers/ransack.rb`.

### Annotations

`annotaterb` auto-annotates models, factories, specs. Annotations appear **before** class definition. Run `bin/rails annotaterb:models:update` after schema change.

### CI (GitHub Actions)

Two jobs on PR and push to `main`:
1. `scan_ruby` — Brakeman security scan
2. `lint` — RuboCop

Full local CI (including setup) runs via `bin/ci`.

### Test Coverage

SimpleCov + `undercover` track branch coverage. `undercover` flags uncovered changed lines. Coverage report written to `coverage/`.

## Spec Driven Development

Rules and spec templates in `.claude/rules/specs/`. Before implementing feature, create or reference spec template for that domain.

### Services

- Live in `app/services/namespace/name.rb`, expose `#call`
- **No DB inserts** — receive already-persisted objects as arguments
- Specs use `instance_double` and `build_stubbed` — never `create` or `save!`
- Full template: `.claude/rules/specs/services.md`

### Controllers

- Delegate all business logic to services — no logic in controller
- Specs validate: HTTP status, redirect/render, service invoked with correct args
- **No DB inserts** — models and users are `instance_double`
- Full template: `.claude/rules/specs/controllers.md`

### System Specs (UI / JS)

- Driver: Cuprite (headless Chrome, `spec/support/cuprite.rb`, window 1200x800)
- `js: true` only when Stimulus/Turbo behavior is under test — otherwise rack_test
- `create` **allowed** — system specs are full integration, unlike services/controllers
- Validate only what user sees in browser, not business logic
- Full template: `.claude/rules/specs/system_specs.md`

### ViewComponent

`gem 'view_component', '4.8.0'` — instalado y en uso activo.

- Archivos: `app/components/<namespace>/<name>_component.rb` + `app/components/<namespace>/<name>_component.html.erb`
- Render en vistas: `render Namespace::NameComponent.new(attr: val)`
- Specs: `spec/components/<namespace>/<name>_component_spec.rb`, `type: :component`, `render_inline(described_class.new(...))`
- Usar ViewComponent para UI reusable. Partials solo para fragmentos simples sin lógica.
