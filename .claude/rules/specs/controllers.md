# Template: Controller Spec

## Regla central

**Los specs de controllers NO hacen inserts a la BD.** Los controllers delegan lógica a services — el spec solo valida HTTP (status, redirect, render) y que el service correcto fue invocado.

## Lo que un controller spec valida

1. Status HTTP de la respuesta
2. Redirect o template renderizado
3. Que el service fue llamado con los parámetros correctos
4. Que se asignaron las variables de instancia necesarias para la vista

## Template del spec

```ruby
require 'rails_helper'

RSpec.describe Namespace::ModelsController, type: :controller do
  # Autenticación: stub del usuario autenticado
  let(:tenant)  { instance_double('Core::Tenant', id: 1) }
  let(:user)    { instance_double('Core::User', id: 1, tenant: tenant) }

  before { allow(controller).to receive(:current_user).and_return(user) }

  describe 'GET #index' do
    let(:service) { instance_double('Namespace::ListModelsService') }

    before do
      allow(Namespace::ListModelsService).to receive(:new).and_return(service)
      allow(service).to receive(:call).and_return([])
    end

    it 'returns 200' do
      get :index
      expect(response).to have_http_status(:ok)
    end

    it 'calls the service' do
      expect(service).to receive(:call)
      get :index
    end
  end

  describe 'POST #create' do
    let(:service) { instance_double('Namespace::CreateModelService') }
    let(:params)  { { model: { name: 'Test' } } }

    before do
      allow(Namespace::CreateModelService).to receive(:new).and_return(service)
    end

    context 'cuando el service tiene éxito' do
      before { allow(service).to receive(:call).and_return(true) }

      it 'redirects' do
        post :create, params: params
        expect(response).to redirect_to(namespace_models_path)
      end
    end

    context 'cuando el service falla' do
      before { allow(service).to receive(:call).and_return(false) }

      it 'renderiza :new' do
        post :create, params: params
        expect(response).to render_template(:new)
      end
    end
  end
end
```

## Reglas de mocking en controller specs

| Qué necesitas | Cómo hacerlo |
|---------------|-------------|
| Usuario autenticado | `allow(controller).to receive(:current_user).and_return(instance_double(...))` |
| Modelo para mostrar | `instance_double('Namespace::Modelo', id: 1, attr: val)` |
| Service invocado | `instance_double` + stub `new` + stub `call` |
| Colección para index | `allow(service).to receive(:call).and_return([])` |

## Lo que NUNCA va en un controller spec

```ruby
# ❌ Prohibido
let(:modelo) { create(:factory_name) }
before { ActsAsTenant.current_tenant = create(:tenant) }
```

## Convención de archivos

```
app/controllers/namespace/models_controller.rb
spec/controllers/namespace/models_controller_spec.rb
```
