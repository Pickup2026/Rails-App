# Spec Driven Development

This directory contains templates and conventions for writing specs before implementing.

## Flow

1. Create spec in `spec/` following the template for the corresponding domain
2. Verify the spec fails (`rspec spec/path/to/spec.rb` — must go red)
3. Implement until green
4. Run `bin/rails annotaterb:models:update` if schema changed

## Available templates

- `models.md` — for ActiveRecord models
- `services.md` — for services (no DB inserts, pure mocking)
- `controllers.md` — for controllers (no DB inserts, validates HTTP + service invocation)
- `system_specs.md` — for UI flows with Capybara + Cuprite (JS/Stimulus/Turbo)
