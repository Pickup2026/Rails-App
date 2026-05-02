# Template: Service Spec

## Regla central

**Los services NO hacen inserts a la BD.** Los specs de services usan mocking — nunca `FactoryBot.create` ni `save!`. Esto garantiza que el spec valida comportamiento puro, no estado persistido.

## Estructura de un service

```ruby
# app/services/namespace/nombre_del_service.rb
module Namespace
  class NombreDelService
    def initialize(param1, param2)
      @param1 = param1
      @param2 = param2
    end

    def call
      # lógica — sin save, create, ni insert a BD
    end

    private

    attr_reader :param1, :param2
  end
end
```

El service recibe objetos ya persistidos (o mocks) como argumentos. **No los persiste internamente.**

## Template del spec

```ruby
require 'rails_helper'

RSpec.describe Namespace::NombreDelService do
  subject(:service) { described_class.new(param1, param2) }

  # Usar build_stubbed — nunca create
  let(:param1) { instance_double('Namespace::Modelo', id: 1, nombre: 'Test') }
  let(:param2) { 'valor' }

  describe '#call' do
    context 'cuando [condición happy path]' do
      it 'hace [comportamiento esperado]' do
        expect(param1).to receive(:metodo_esperado)

        service.call
      end

      it 'retorna [valor esperado]' do
        allow(param1).to receive(:metodo_esperado).and_return(true)

        expect(service.call).to eq(valor_esperado)
      end
    end

    context 'cuando [condición de error]' do
      before { allow(param1).to receive(:metodo).and_return(false) }

      it 'lanza [excepción] / retorna [fallo]' do
        expect { service.call }.to raise_error(Namespace::NombreDelService::Error)
      end
    end
  end
end
```

## Reglas de mocking en service specs

| Qué necesitas | Cómo hacerlo |
|---------------|-------------|
| Modelo AR como argumento | `instance_double('Namespace::Modelo', attr: val)` |
| Otro service como dependencia | `instance_double('Namespace::OtroService')` inyectado o stubbado |
| Verificar que se envió email | `expect(Mailer).to receive(:método).and_return(double(deliver_later: nil))` |
| Verificar que se encoló job | `expect(NombreJob).to receive(:perform_later)` |
| Modelo simple sin lógica | `build_stubbed(:factory_name)` — permitido, no toca BD |

## Lo que NUNCA va en un service spec

```ruby
# ❌ Prohibido
let(:modelo) { create(:factory_name) }
allow(modelo).to receive(:save!)
modelo.update!(attr: val)
```

## Convención de archivos

```
app/services/namespace/nombre_del_service.rb
spec/services/namespace/nombre_del_service_spec.rb
```
