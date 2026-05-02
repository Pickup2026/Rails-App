# Template: System Specs (Capybara + Cuprite)

## Setup

Driver configurado en `spec/support/cuprite.rb` — window 1200x800, JS habilitado con `:cuprite`.
Requerido en `spec/rails_helper.rb` via `require 'support/cuprite'`.

## Cuándo usar system specs

- Flujos críticos de usuario (crear reserva, login, form multi-step)
- Comportamiento de Stimulus controllers (toggle, validación inline, DOM mutation)
- Interacciones Turbo (frame reload, stream update)

**No** escribir system spec para cada CRUD — solo flujos con JS o flujos de negocio críticos.

## Template base (sin JS)

```ruby
require 'rails_helper'

RSpec.describe 'Namespace::Feature', type: :system do
  let(:tenant) { create(:tenant) }
  let(:user)   { create(:user, tenant: tenant) }

  before { sign_in user }  # helper de Sorcery o equivalente

  scenario 'usuario puede hacer X' do
    visit namespace_models_path

    expect(page).to have_text('Título esperado')
  end
end
```

## Template con JS / Stimulus

```ruby
require 'rails_helper'

RSpec.describe 'Namespace::Feature con JS', type: :system do
  let(:tenant) { create(:tenant) }
  let(:user)   { create(:user, tenant: tenant) }

  before { sign_in user }

  scenario 'stimulus controller responde a interacción', js: true do
    visit namespace_models_path

    # Trigger de Stimulus
    click_button 'Abrir panel'

    # Verificar mutación del DOM
    expect(page).to have_css('[data-controller="panel"][data-panel-open-value="true"]')
    expect(page).to have_css('.panel', visible: true)
  end

  scenario 'turbo frame actualiza contenido', js: true do
    visit namespace_models_path

    within 'turbo-frame#lista' do
      click_link 'Filtrar'
    end

    expect(page).to have_css('turbo-frame#lista', text: 'Resultado filtrado')
  end
end
```

## Matchers útiles para Stimulus + Hotwire

```ruby
# Verificar data attributes de Stimulus
expect(page).to have_css('[data-controller="nombre"]')
expect(page).to have_css('[data-action="click->nombre#metodo"]')

# Esperar animaciones / async (Cuprite auto-waits, pero si necesitas más)
expect(page).to have_css('.elemento', wait: 5)

# Turbo frames
expect(page).to have_css('turbo-frame#id')

# Turbo streams (verificar DOM resultante, no el stream en sí)
expect(page).to have_css('#elemento-actualizado', text: 'nuevo contenido')

# Formularios
fill_in 'Nombre', with: 'Valor'
select 'Opción', from: 'Campo select'
check 'Checkbox label'
click_button 'Guardar'
```

## Reglas

| Regla | Razón |
|-------|-------|
| `js: true` solo cuando hay JS real que probar | Sin JS, Cuprite añade overhead innecesario |
| `create` permitido — system specs son integración completa | A diferencia de services/controllers, aquí se toca BD |
| Un `scenario` por flujo, no por assertion | System specs son lentos — agrupar flujo completo |
| Usar `within` para acotar scope | Evita falsos positivos en páginas con elementos repetidos |
| No probar lógica de negocio aquí | Eso va en model/service specs |

## Convención de archivos

```
spec/system/namespace/feature_spec.rb
```

## Lo que NO va en system specs

```ruby
# ❌ No testear lógica de negocio
expect(modelo.estado).to eq('activo')

# ❌ No verificar queries o callbacks
expect(Modelo).to receive(:create)

# ✅ Solo verificar lo que el usuario ve en el browser
expect(page).to have_text('Reserva creada exitosamente')
```
