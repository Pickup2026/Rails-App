# Template: Model Spec

Usar este template al crear specs para modelos ActiveRecord.

```ruby
# == Schema Information
# (annotaterb lo completa automático)

require 'rails_helper'

RSpec.describe Namespace::ModelName, type: :model do
  # Factory
  subject(:model) { build(:factory_name) }

  # Associations
  describe 'associations' do
    # it { is_expected.to belong_to(:tenant) }
    # it { is_expected.to have_many(:items) }
  end

  # Validations
  describe 'validations' do
    # it { is_expected.to validate_presence_of(:name) }
    # it { is_expected.to validate_uniqueness_of(:slug).scoped_to(:tenant_id) }
  end

  # AASM state machine (si aplica)
  describe 'state machine' do
    # describe 'transitions' do ...
  end

  # Scopes
  describe 'scopes' do
    # describe '.active' do ...
  end

  # Instance methods
  describe '#method_name' do
    # context 'when ...' do ...
  end
end
```

## Notas

- Factory en `spec/factories/<namespace>/<model>.rb`, clase explícita: `class: 'Namespace::Model'`
- `shoulda-matchers` disponible para `validate_*` y `belong_to`/`have_many`
- `acts_as_tenant` en tests: usar `ActsAsTenant.with_tenant(tenant) { ... }` o configurar en `before`
