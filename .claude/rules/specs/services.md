# Template: Service Spec

## Core rule

**Services do NOT insert to the DB.** Service specs use mocking — never `FactoryBot.create` or `save!`. This ensures the spec validates pure behavior, not persisted state.

## Service structure

```ruby
# app/services/namespace/service_name.rb
module Namespace
  class ServiceName
    def initialize(param1, param2)
      @param1 = param1
      @param2 = param2
    end

    def call
      # logic — no save, create, or DB insert
    end

    private

    attr_reader :param1, :param2
  end
end
```

The service receives already-persisted objects (or mocks) as arguments. **It does not persist them internally.**

## Spec template

```ruby
require 'rails_helper'

RSpec.describe Namespace::ServiceName do
  subject(:service) { described_class.new(param1, param2) }

  # Use build_stubbed — never create
  let(:param1) { instance_double('Namespace::Model', id: 1, name: 'Test') }
  let(:param2) { 'value' }

  describe '#call' do
    context 'when [happy path condition]' do
      it 'does [expected behavior]' do
        expect(param1).to receive(:expected_method)

        service.call
      end

      it 'returns [expected value]' do
        allow(param1).to receive(:expected_method).and_return(true)

        expect(service.call).to eq(expected_value)
      end
    end

    context 'when [error condition]' do
      before { allow(param1).to receive(:method).and_return(false) }

      it 'raises [exception] / returns [failure]' do
        expect { service.call }.to raise_error(Namespace::ServiceName::Error)
      end
    end
  end
end
```

## Mocking rules in service specs

| What you need | How to do it |
|---------------|-------------|
| AR model as argument | `instance_double('Namespace::Model', attr: val)` |
| Another service as dependency | `instance_double('Namespace::OtherService')` injected or stubbed |
| Verify email was sent | `expect(Mailer).to receive(:method).and_return(double(deliver_later: nil))` |
| Verify job was enqueued | `expect(JobName).to receive(:perform_later)` |
| Simple model without logic | `build_stubbed(:factory_name)` — allowed, does not touch DB |

## What NEVER goes in a service spec

```ruby
# ❌ Forbidden
let(:model) { create(:factory_name) }
allow(model).to receive(:save!)
model.update!(attr: val)
```

## File convention

```
app/services/namespace/service_name.rb
spec/services/namespace/service_name_spec.rb
```
