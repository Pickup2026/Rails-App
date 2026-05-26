## 1. Goal

Reemplazar las referencias versionadas a `Kodim`/`kodim`/`KODIM` por `Pickup`/`pickup`/`PICKUP` donde representan el nombre de este proyecto, sin editar manualmente artefactos generados.

## 2. Approach

Separar el cambio en cinco capas: marca visible, identificadores internos, configuración externa, specs/fixtures y documentación. Este enfoque evita dejar referencias residuales en código fuente y mantiene las convenciones del repo, especialmente ViewComponent bajo `app/components/` con specs en `spec/components/`. Los bundles bajo `app/assets/builds/` se regeneran con `yarn build` y `yarn build:css`; no se editan directamente porque solo `app/assets/builds/.keep` está versionado.

## 3. File Changes

### Marca visible en UI

- **Modify** `app/components/authentication/login_card_component.html.erb:1,3,5,12,21` — cambiar la marca del login de `Kodim` a `Pickup`, usar el componente renombrado `Ui::PickupMarkComponent`, cambiar placeholder `you@kodim.tech` a un dominio de ejemplo Pickup.
- **Modify** `app/components/authentication/page_footer_component.html.erb:7,18` — cambiar `© 2026 Kodim` a `© 2026 Pickup`.
- **Modify** `app/components/admin/layout/header_component.html.erb:7` — cambiar el nombre visible en el header admin a `Pickup`.
- **Modify** `app/views/layouts/admin.html.erb:6,9` — cambiar `<title>Kodim` a `<title>Pickup` y actualizar la clave de `localStorage` si se renombra el namespace de tema.
- **Modify** `app/views/layouts/authentication.html.erb:6` — cambiar `<title>Kodim` a `<title>Pickup`.
- **Modify** `app/views/admin/dashboard/index.html.erb:11` — cambiar copy `Kodim's customer base` a copy de Pickup.

### Identificadores internos derivados de la marca

- **Create** `app/components/ui/pickup_mark_component.rb` — reemplazo de clase `Ui::KodimMarkComponent` por `Ui::PickupMarkComponent` siguiendo el patrón actual de ViewComponent.
- **Create** `app/components/ui/pickup_mark_component.html.erb` — reemplazo del template del mark, cambiando clase CSS `ui-kodim-mark` a `ui-pickup-mark`.
- **Delete** `app/components/ui/kodim_mark_component.rb` — retirar clase vieja para evitar referencias `Kodim` en autoload.
- **Delete** `app/components/ui/kodim_mark_component.html.erb` — retirar template viejo después de migrar usos.
- **Modify** `app/assets/stylesheets/components/authentication.css:52,55` — cambiar comentario `Ui::KodimMarkComponent` y selector `.ui-kodim-mark` a `Ui::PickupMarkComponent` / `.ui-pickup-mark`.
- **Modify** `app/assets/stylesheets/application.tailwind.css:7,48,53,57,67,74,75,78,79,82,83` — renombrar tokens/comentarios/utilidades `kodim-*` a `pickup-*`, incluyendo keyframes `pickup-fade-up`, `pickup-spin`, `pickup-shake`, utility `pickup-grid-bg`, `animate-pickup-fade-up`, `animate-pickup-shake`, `animate-pickup-spin`.
- **Modify** `app/components/ui/primary_button_component.html.erb:7` — cambiar `animate-kodim-spin` a `animate-pickup-spin`.
- **Modify** `app/components/ui/toast_component.html.erb:4` — cambiar `animate-kodim-fade-up` a `animate-pickup-fade-up`.
- **Modify** `app/views/authentication/sessions/new.html.erb:5` — cambiar `kodim-grid-bg` a `pickup-grid-bg`.
- **Modify** `app/javascript/controllers/shared/theme_controller.js:5,17` — cambiar clave `kodim-theme` a `pickup-theme`; opcionalmente migrar leyendo la clave antigua una vez para no resetear preferencias existentes.

### Configuración e infraestructura

- **Modify** `config/deploy.yml:9` — cambiar `app.kodim.tech` al host real de Pickup. Si aún no existe dominio, usar placeholder temporal documentado, no un dominio inventado para producción.
- **Modify** `config/environments/development.rb:5` — cambiar `local.kodim.tech` a `local.pickup...` según el dominio local que se vaya a usar.
- **Modify** `README.md:17` — cambiar bucket de ejemplo `kodim-uploads` a bucket Pickup, por ejemplo `pickup-uploads`, si ese será el nombre real en Cloudflare R2.

### Specs y fixtures

- **Create** `spec/components/ui/pickup_mark_component_spec.rb` — reemplazo del spec del componente renombrado, describiendo `Ui::PickupMarkComponent`.
- **Delete** `spec/components/ui/kodim_mark_component_spec.rb` — retirar spec viejo tras migrar el componente.
- **Modify** `spec/components/ui/modal_component_spec.rb:7,49` — cambiar texto de ejemplo `Add a new user to Kodim` a `Add a new user to Pickup`.
- **Modify** `spec/controllers/admin/users_controller_spec.rb:59,119,123,156,162` — actualizar emails fixture `@kodim.tech` a dominio Pickup consistente.
- **Modify** `spec/services/admin/users/update_spec.rb:7` — actualizar email fixture `ada@kodim.tech`.
- **Modify** `spec/models/core/tenant_spec.rb:71,82` — actualizar `owner@kodim.ec` y expectativa asociada.
- **Modify** `spec/system/authentication/login_spec.rb:4,11,21` — actualizar email de login fixture.
- **Modify** `spec/system/admin/tenants_spec.rb:4,8` — actualizar email admin fixture.
- **Modify** `spec/system/admin/users_spec.rb:4,8,24,29,47,51,67,71,86,89,91,97,98,104` — actualizar fixtures, selectores de texto y expectativas de emails `@kodim.tech`.
- **Modify** `spec/system/admin/tenant_show_spec.rb:4,5,6,11,35,47,49,51,76,82,83` — cambiar tenant fixture `Kodim`/`kodim` y emails `@kodim.*` a `Pickup`/`pickup` y dominio Pickup.
- **Modify** `spec/system/admin/dashboard_spec.rb:6,12,26,36` — actualizar email de login fixture.
- **Modify** `spec/system/admin/dashboard_screenshot_spec.rb:6,14` — actualizar email de login fixture.

### Documentación e instrucciones del repo

- **Modify** `CLAUDE.md:20` — cambiar referencia de deploy `app.kodim.tech`; si se actualiza `CLAUDE.md`, también actualizar `AGENTS.md` en el mismo cambio según la regla del repo.
- **Modify** `AGENTS.md:58` — cambiar referencia de deploy `app.kodim.tech` en paralelo con `CLAUDE.md`.
- **Modify** `.claude/docs/architecture.md:107` — cambiar `KodimMarkComponent` a `PickupMarkComponent`.
- **Modify** `.claude/docs/conventions.md:32` — cambiar `KodimMarkComponent` a `PickupMarkComponent`.
- **Modify** `.claude/docs/phases.md:22` — cambiar `KodimMarkComponent` a `PickupMarkComponent`.
- **Modify** `.claude/docs/kathy-pipeline.md:3` — cambiar `KODIM milestone` a `PICKUP milestone`, salvo que `KODIM` sea todavía la clave real del tracker.
- **Modify** `.claude/skills/sdd-plan/SKILL.md:189` — cambiar ejemplo `KODIM-92...` a `PICKUP-92...`, salvo que `KODIM` sea la clave real de Linear.
- **Modify** `.agents/skills/sdd-plan/SKILL.md:189` — mismo cambio del ejemplo `KODIM-92...`.
- **Modify** `.opencode/skills/sdd-implement/SKILL.md:24` — cambiar ejemplo `KODIM-123-feature.md` a `PICKUP-123-feature.md`, salvo que `KODIM` siga siendo clave real de Linear.

### No editar directamente

- **No direct modification** `app/assets/builds/application.js`, `app/assets/builds/application.css`, `app/assets/builds/application.js.map` — contienen referencias generadas; deben actualizarse corriendo `yarn build` y `yarn build:css` después del cambio fuente.
- **Optional / local cleanup** `.idea/workspace.xml`, `.idea/dataSources/data_sources_history.xml`, `.junie/plans/login-checklist.md` — aparecen con `rg --hidden --no-ignore`, pero no salieron en `git grep`; tratarlos como metadatos locales o históricos, no como cambio principal versionado.

## 4. Implementation Steps

### Task 1: Rename the UI brand component

1. Create `app/components/ui/pickup_mark_component.rb` from `app/components/ui/kodim_mark_component.rb`, changing class name from `Ui::KodimMarkComponent` to `Ui::PickupMarkComponent`.
2. Create `app/components/ui/pickup_mark_component.html.erb` from `app/components/ui/kodim_mark_component.html.erb`, changing `.ui-kodim-mark` to `.ui-pickup-mark`.
3. Update `app/components/authentication/login_card_component.html.erb:3` to render `Ui::PickupMarkComponent.new(size: 36, radius: 10)`.
4. Delete `app/components/ui/kodim_mark_component.rb` and `app/components/ui/kodim_mark_component.html.erb` after all callers are migrated.
5. Create `spec/components/ui/pickup_mark_component_spec.rb` from `spec/components/ui/kodim_mark_component_spec.rb`, then delete the old spec file.

### Task 2: Rename CSS utilities and source references

1. In `app/assets/stylesheets/components/authentication.css:52,55`, change comment/selector to `Ui::PickupMarkComponent` and `.ui-pickup-mark`.
2. In `app/assets/stylesheets/application.tailwind.css:7,48,53,57,67,74,75,78,79,82,83`, rename all `kodim` utility/keyframe names to `pickup` equivalents.
3. Update consumers: `app/components/authentication/login_card_component.html.erb:1`, `app/components/ui/primary_button_component.html.erb:7`, `app/components/ui/toast_component.html.erb:4`, and `app/views/authentication/sessions/new.html.erb:5`.
4. In `app/javascript/controllers/shared/theme_controller.js:5,17` and `app/views/layouts/admin.html.erb:9`, switch `kodim-theme` to `pickup-theme`; optionally read `kodim-theme` as fallback for one release.

### Task 3: Replace visible brand strings

1. Update login UI in `app/components/authentication/login_card_component.html.erb:5,12,21` to `Pickup` and a Pickup email placeholder.
2. Update footer in `app/components/authentication/page_footer_component.html.erb:7,18` to `© 2026 Pickup`.
3. Update admin header in `app/components/admin/layout/header_component.html.erb:7` to `Pickup`.
4. Update layout titles in `app/views/layouts/admin.html.erb:6` and `app/views/layouts/authentication.html.erb:6` to `Pickup`.
5. Update dashboard copy in `app/views/admin/dashboard/index.html.erb:11` to reference Pickup.

### Task 4: Update config and docs

1. Update `config/deploy.yml:9`, `config/environments/development.rb:5`, and `README.md:17` with the approved Pickup domain/bucket values.
2. Update `CLAUDE.md:20` and `AGENTS.md:58` together, preserving the repo instruction that both stay in sync.
3. Update component references in `.claude/docs/architecture.md:107`, `.claude/docs/conventions.md:32`, and `.claude/docs/phases.md:22`.
4. Update project-key examples in `.claude/docs/kathy-pipeline.md:3`, `.claude/skills/sdd-plan/SKILL.md:189`, `.agents/skills/sdd-plan/SKILL.md:189`, and `.opencode/skills/sdd-implement/SKILL.md:24` only if `PICKUP` is the correct tracker key.

### Task 5: Update specs and fixtures

1. Replace `@kodim.tech` / `@kodim.ec` fixtures with consistent Pickup-domain fixtures in controller, service, model, and system specs listed above.
2. Replace tenant fixture `name: "Kodim", slug: "kodim"` and corresponding expectations in `spec/system/admin/tenant_show_spec.rb` with `Pickup` / `pickup`.
3. Update `spec/components/ui/modal_component_spec.rb:7,49` to assert Pickup text.
4. Keep spec behavior unchanged; only change fixture values and renamed component class paths.

### Task 6: Regenerate generated assets and verify no references remain

1. Run `yarn build` to regenerate `app/assets/builds/application.js` from `app/javascript/controllers/shared/theme_controller.js`.
2. Run `yarn build:css` to regenerate `app/assets/builds/application.css` from `app/assets/stylesheets/application.tailwind.css`.
3. Run `git grep -n -i kodim` to confirm no tracked source references remain, except any intentionally retained external tracker key.

## 5. Acceptance Criteria

- `git grep -n -i kodim` returns no tracked matches, or only explicitly approved exceptions for an external tracker key.
- Login page source renders `Pickup` in the brand name, subtitle, document title, footer, and email placeholder instead of `Kodim`.
- Admin layout source renders `Pickup` in the document title and header brand.
- `Ui::PickupMarkComponent` exists under `app/components/ui/` and `Ui::KodimMarkComponent` no longer exists in tracked source.
- CSS source contains `pickup-grid-bg`, `animate-pickup-fade-up`, `animate-pickup-spin`, and no `kodim-*` utility/keyframe names.
- Theme persistence uses `pickup-theme` in both `app/javascript/controllers/shared/theme_controller.js` and the inline script in `app/views/layouts/admin.html.erb`.
- Specs use Pickup fixture domains and no expectations assert `Kodim`, `kodim`, or `@kodim.*`.
- Generated build files reflect the updated JS/CSS after running build commands, without manual edits to `app/assets/builds/application.js`, `app/assets/builds/application.css`, or `app/assets/builds/application.js.map`.

## 6. Verification Steps

- Search tracked source: `git grep -n -i kodim`.
- Search full workspace, excluding heavy/runtime directories: `rg --hidden --no-ignore -n -i "kodim" --glob '!node_modules/**' --glob '!.git/**' --glob '!tmp/**' --glob '!log/**' --glob '!storage/**' --glob '!coverage/**' .`.
- Run component specs: `bin/rspec spec/components/ui/pickup_mark_component_spec.rb spec/components/ui/modal_component_spec.rb`.
- Run affected request/system specs: `bin/rspec spec/controllers/admin/users_controller_spec.rb spec/services/admin/users/update_spec.rb spec/models/core/tenant_spec.rb spec/system/authentication/login_spec.rb spec/system/admin/dashboard_spec.rb spec/system/admin/tenants_spec.rb spec/system/admin/users_spec.rb spec/system/admin/tenant_show_spec.rb`.
- Run frontend builds: `yarn build` and `yarn build:css`.
- Manual check in browser: visit login and admin dashboard, confirm visible brand is `Pickup` and theme toggle still persists after reload.

## 7. Risks & Mitigations

- **Unknown external identifiers:** `app.kodim.tech`, `local.kodim.tech`, `kodim-uploads`, and `@kodim.*` need approved replacements. Mitigation: choose canonical values before implementation, or leave non-production placeholders clearly documented.
- **Renaming component files can break Zeitwerk/ViewComponent autoloading:** old `Ui::KodimMarkComponent` file/class names must be removed only after all references are updated. Mitigation: run component specs and `git grep -n "KodimMarkComponent"`.
- **Renaming CSS utility classes can silently break styling:** every consumer of `animate-kodim-*` and `kodim-grid-bg` must move with the Tailwind definitions. Mitigation: run `yarn build:css` and search for `kodim-` afterward.
- **Theme localStorage key migration can reset user theme preference:** switching from `kodim-theme` to `pickup-theme` loses old saved theme. Mitigation: optionally read `kodim-theme` as a fallback and write `pickup-theme` on first load.
- **Generated assets can stay stale:** source changes do not update `app/assets/builds/` until builds run. Mitigation: run `yarn build` and `yarn build:css` after source edits.