# Template: Model Spec

Use this template when creating specs for ActiveRecord models.

```ruby
# == Schema Information
# (annotaterb fills this in automatically)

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

  # AASM state machine (if applicable)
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

## Notes

- Factory in `spec/factories/<namespace>/<model>.rb`, explicit class: `class: 'Namespace::Model'`
- `shoulda-matchers` available for `validate_*` and `belong_to`/`have_many`
- `acts_as_tenant` in tests: use `ActsAsTenant.with_tenant(tenant) { ... }` or configure in `before`
