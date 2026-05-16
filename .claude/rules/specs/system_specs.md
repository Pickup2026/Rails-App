# Template: System Specs (Capybara + Cuprite)

## Setup

Driver configured in `spec/support/cuprite.rb` — window 1200x800, JS enabled with `:cuprite`.
Required in `spec/rails_helper.rb` via `require 'support/cuprite'`.

## When to use system specs

- Critical user flows (create booking, login, multi-step form)
- Stimulus controller behavior (toggle, inline validation, DOM mutation)
- Turbo interactions (frame reload, stream update)

**Do not** write system spec for every CRUD — only JS flows or critical business flows.

## Base template (no JS)

```ruby
require 'rails_helper'

RSpec.describe 'Namespace::Feature', type: :system do
  let(:tenant) { create(:tenant) }
  let(:user)   { create(:user, tenant: tenant) }

  before { sign_in user }  # Sorcery helper or equivalent

  scenario 'user can do X' do
    visit namespace_models_path

    expect(page).to have_text('Expected title')
  end
end
```

## Template with JS / Stimulus

```ruby
require 'rails_helper'

RSpec.describe 'Namespace::Feature with JS', type: :system do
  let(:tenant) { create(:tenant) }
  let(:user)   { create(:user, tenant: tenant) }

  before { sign_in user }

  scenario 'stimulus controller responds to interaction', js: true do
    visit namespace_models_path

    # Stimulus trigger
    click_button 'Open panel'

    # Verify DOM mutation
    expect(page).to have_css('[data-controller="panel"][data-panel-open-value="true"]')
    expect(page).to have_css('.panel', visible: true)
  end

  scenario 'turbo frame updates content', js: true do
    visit namespace_models_path

    within 'turbo-frame#list' do
      click_link 'Filter'
    end

    expect(page).to have_css('turbo-frame#list', text: 'Filtered result')
  end
end
```

## Useful matchers for Stimulus + Hotwire

```ruby
# Verify Stimulus data attributes
expect(page).to have_css('[data-controller="name"]')
expect(page).to have_css('[data-action="click->name#method"]')

# Wait for animations / async (Cuprite auto-waits, but if you need more)
expect(page).to have_css('.element', wait: 5)

# Turbo frames
expect(page).to have_css('turbo-frame#id')

# Turbo streams (verify resulting DOM, not the stream itself)
expect(page).to have_css('#updated-element', text: 'new content')

# Turbo Frame modal pattern
expect(page).to have_css('dialog.ui-modal[open]')  # modal opened via Stimulus connect
within('dialog.ui-modal', text: 'Title') do
  fill_in 'Field', with: 'value'
  click_button 'Submit'
end

# Actions in <details> dropdown must be triggered (not clicked)
within('tr', text: 'record@example.com') do
  find('summary.ui-datatable__action-menu-btn').click
  find('a', text: 'Editar').trigger('click')
end

# Forms
fill_in 'Name', with: 'Value'
select 'Option', from: 'Select field'
check 'Checkbox label'
click_button 'Save'
```

## Rules

| Rule | Reason |
|------|--------|
| `js: true` only when real JS to test | Without JS, Cuprite adds unnecessary overhead |
| `create` allowed — system specs full integration | Unlike services/controllers, DB touched here |
| One `scenario` per flow, not per assertion | System specs slow — group full flow |
| Use `within` to scope | Avoids false positives on pages with repeated elements |
| No business logic here | Belongs in model/service specs |

## File convention

```
spec/system/namespace/feature_spec.rb
```

## What does NOT go in system specs

```ruby
# ❌ Do not test business logic
expect(model.status).to eq('active')

# ❌ Do not verify queries or callbacks
expect(Model).to receive(:create)

# ✅ Only verify what the user sees in the browser
expect(page).to have_text('Booking created successfully')
```