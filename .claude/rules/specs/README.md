# Spec Driven Development

Este directorio contiene templates y convenciones para escribir specs antes de implementar.

## Flujo

1. Crear spec en `spec/` siguiendo el template del dominio correspondiente
2. Verificar que el spec falla (`rspec spec/path/to/spec.rb` — debe dar red)
3. Implementar hasta green
4. Correr `bin/rails annotaterb:models:update` si hubo cambios en schema

## Templates disponibles

- `models.md` — para modelos ActiveRecord
- `services.md` — para services (sin inserts a BD, mocking puro)
- `controllers.md` — para controllers (sin inserts a BD, valida HTTP + invocación de services)
- `system_specs.md` — para flujos UI con Capybara + Cuprite (JS/Stimulus/Turbo)
