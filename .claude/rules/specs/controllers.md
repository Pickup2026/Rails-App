# Template: Controller Spec

## Core rule

**Controller specs do NOT insert to the DB.** Controllers delegate logic to services — the spec only validates HTTP (status, redirect, render) and that the correct service was invoked.

## What a controller spec validates

1. HTTP status of the response
2. Redirect or rendered template
3. That the service was called with the correct parameters
4. That the instance variables needed by the view were assigned

## Spec template

```ruby
require 'rails_helper'

RSpec.describe Namespace::ModelsController, type: :controller do
  # Auth: stub the authenticated user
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

    context 'when the service succeeds' do
      before { allow(service).to receive(:call).and_return(true) }

      it 'redirects' do
        post :create, params: params
        expect(response).to redirect_to(namespace_models_path)
      end
    end

    context 'when the service fails' do
      before { allow(service).to receive(:call).and_return(false) }

      it 'renders :new' do
        post :create, params: params
        expect(response).to render_template(:new)
      end
    end
  end
end
```

## Mocking rules in controller specs

| What you need | How to do it |
|---------------|-------------|
| Authenticated user | `allow(controller).to receive(:current_user).and_return(instance_double(...))` |
| Model to display | `instance_double('Namespace::Model', id: 1, attr: val)` |
| Invoked service | `instance_double` + stub `new` + stub `call` |
| Collection for index | `allow(service).to receive(:call).and_return([])` |

## What NEVER goes in a controller spec

```ruby
# ❌ Forbidden
let(:model) { create(:factory_name) }
before { ActsAsTenant.current_tenant = create(:tenant) }
```

## File convention

```
app/controllers/namespace/models_controller.rb
spec/controllers/namespace/models_controller_spec.rb
```
