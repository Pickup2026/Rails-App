# CLAUDE.md

Guidance for Claude Code (claude.ai/code) working in this repo.

## Stack

- **Ruby** 4.0.2 / **Rails** 8.1.3 / **Node** 22.22.0
- **Database**: PostgreSQL — Neon en prod (branching dev/test/prod), local en dev
- **Background jobs**: GoodJob (`gem 'good_job', '~> 4.9'`) — NO Solid Queue. Inicia junto con `bin/dev` vía Procfile.dev.
- **Storage**: Cloudflare R2 vía Active Storage — activo en prod (`cloudflare.r2.*` en credentials, `config/initializers/aws.rb`)
- **Frontend**: Hotwire (Turbo + Stimulus), Tailwind CSS v4 via `@tailwindcss/cli`, esbuild — NO React, NO Vite
- **LLM**: RubyLLM gem — tools en `app/tools/`, agents en `app/agents/`, prompts en `app/prompts/`, schemas en `app/schemas/`
- **Auth**: Sorcery (`gem 'sorcery', '0.18.0'`) — NO Devise. `authenticates_with_sorcery!` en `Core::User`. `require_login` via `before_action` en controllers.
- **Multitenancy**: `acts_as_tenant` (`gem 'acts_as_tenant', '1.0.1'`) — NO apartment, NO subdomain. Tenant desde `current_user.primary_tenant`.
- **UI components**: ViewComponent (`gem 'view_component', '4.8.0'`) — para UI reutilizable con lógica. Partials para markup simple.
- **Icons**: Rails Icons con Lucide — CI sincroniza con `rails generate rails_icons:sync --libraries=lucide` antes de assets.
- **Email**: Resend (`gem 'resend', '1.3.0'`) — ActionMailer delivery method.
- **State machine**: AASM (`gem 'aasm', '5.5.2'`)
- **Env vars**: Doppler (secretos sensibles van a Rails credentials)
- **Deploy**: Kamal 2 en Hetzner (`app.pickup.app`)

## Lo que NO hacer

Decisiones no-negociables — Claude Code NO debe sugerir estas alternativas:

- **No Devise** — Sorcery es el gem de auth.
- **No API REST puro** — monolito server-rendered con Hotwire. JSON solo para webhooks, integraciones externas y Turbo Streams que lo requieran.
- **No React ni Vite** — el frontend vive en Rails views + Tailwind + Stimulus.
- **No Solid Queue** — GoodJob es el adaptador de Active Job.
- **No subdomain strategy en `acts_as_tenant`** — el tenant viene del usuario autenticado, no del host.
- **No `apartment` gem** — `acts_as_tenant` es la única estrategia multi-tenancy.
- **No `.env` commiteados** — Doppler para env vars no-secretas, Rails credentials para secretos.
- **No ViewComponent para markup sin lógica** — usar partial. ViewComponent cuando hay lógica de presentación.
- **No pre-renderizar modales por fila** — usar Turbo Frame modal pattern: un `turbo_frame_tag :modal` en el layout, links con `data-turbo-frame="modal"`, Stimulus abre `<dialog>` en `connect()`, Turbo Stream limpia modal y dispara `turbo_stream.refresh request_id: nil` en success para que `index` recargue el listado.

## Commands

```bash
bin/setup --skip-server            # Setup deps + DB, sin levantar servidor
bin/dev                            # Start dev server (Rails + esbuild + Tailwind + GoodJob via Procfile.dev)
bin/rails s                        # Rails only
bin/ci                             # Full local CI: setup, rubocop, importmap audit, brakeman

bin/rspec                          # All specs
bin/rspec spec/models/             # Single folder
bin/rspec spec/models/core/tenant_spec.rb  # Single file

bin/rubocop                        # Lint
bin/rubocop -a                     # Auto-fix
bin/brakeman --quiet --no-pager    # Security scan

bin/rails db:migrate               # Run migrations
bin/rails db:schema:load           # Load schema (faster than migrate from scratch)
bin/rails annotaterb:models:update # Re-annotate models after schema change
bin/rails stimulus:manifest:update # Actualizar app/javascript/controllers/index.js al agregar Stimulus controllers

yarn build                         # Manual JS build (solo si bin/dev no está corriendo)
yarn build:css                     # Manual CSS build (solo si bin/dev no está corriendo)
```

## Architecture

### Namespaces

Models organized by domain namespace with matching table prefixes:

| Namespace | Table prefix | Scope | Estado |
|-----------|-------------|-------|--------|
| `Core::` | `core_` | Models, controllers, views | Active — tenant, user, auth |
| `Kalendar::` | `kalendar_` | Models, controllers, views | Planned |
| `Admin::` | — (solo controllers/views) | Panel interno `/admin` | Active |
| `Customer::` | — (solo controllers/views) | Panel del tenant `/customer` | Active |
| `Authentication::` | — (solo controllers) | Sesiones Sorcery | Active |
| `Kathy::` | `kathy_` | Models, services, controllers | Planned — agente WhatsApp |

> `Admin::`, `Customer::` y `Authentication::` son namespaces de controllers/views únicamente — no tienen modelos ActiveRecord propios ni `table_name_prefix`.

Each namespace module with AR models defines `self.table_name_prefix`. Example: `app/models/core.rb`.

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

### Pagination

Pagy global defaults live in `config/initializers/pagy.rb`: default `limit` is 25 and client `max_limit` is 50. Datatable row selectors should offer `[5, 10, 25, 50]`. Do not add per-controller whitelist helpers like `rows_limit`; let Pagy resolve `params[:limit]` and clamp it with `max_limit`.

### Admin Modal Success Responses

Admin create/update flows opened from modal frames should not render or prepare index collections inside mutation actions. On success, Turbo Stream templates should clear the modal frame and refresh the current page so `index` owns the listing load:

```erb
<%= turbo_stream.update "modal", "" %>
<%= turbo_stream.refresh request_id: nil %>
```

Use `request_id: nil` because Turbo ignores refresh actions tagged with the current request id. Keep listing loads owned by `index`; avoid calling listing helpers from `create`/`update` just to render tables.

### Admin Modal Form Styles

All admin modal forms use shared CSS classes from `app/assets/stylesheets/components/admin/modal_form.css`. Never create resource-specific modal form CSS — use the shared classes instead:

- `admin-modal-form` — on the `<form>` element
- `admin-modal-form__fields` — grid container (2-column by default)
- `admin-modal-form__field` — individual field wrapper
- `admin-modal-form__field--full` — full-width field spanning both columns
- `admin-modal-form__field--half` — half-width field (one column)
- `admin-modal-form__field--check` — checkbox + label row
- `admin-modal-form__errors` — error messages container
- `admin-modal-form__actions` — footer with action buttons
- `admin-modal-form__btn` / `--primary` / `--secondary` — action buttons

The `_form.html.erb` partial no longer needs a `modal:` local — these classes are modal-specific by design. For non-modal pages, create a page-specific form class instead.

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

## Nota

Este archivo es **living documentation** — se actualiza cada vez que se toma una decisión de arquitectura relevante. Ver también `AGENTS.md` (mismo contenido en formato compatible con OpenCode).

> Al actualizar `CLAUDE.md`, actualizar `AGENTS.md` en el mismo commit. Son fuente única de verdad para Claude Code y OpenCode respectivamente.
