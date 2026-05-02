# Spec Driven Development

Dir has templates + conventions for writing specs before implementing.

## Flow

1. Create spec in `spec/` following template for corresponding domain
2. Verify spec fails (`rspec spec/path/to/spec.rb` — must go red)
3. Implement until green
4. Run `bin/rails annotaterb:models:update` if schema changed

## Available templates

- `models.md` — ActiveRecord models
- `services.md` — services (no DB inserts, pure mocking)
- `controllers.md` — controllers (no DB inserts, validates HTTP + service invocation)
- `system_specs.md` — UI flows with Capybara + Cuprite (JS/Stimulus/Turbo)