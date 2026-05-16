# Template: Controller Spec

## Core rule

**Controller specs do NOT insert to DB.** Controllers delegate logic to services — spec only validates HTTP (status, redirect, render) and correct service invoked.

## What a controller spec validates

1. HTTP status of response
2. Redirect or rendered template
3. Service called with correct params
4. Instance variables needed by view assigned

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

## Turbo Frame / Turbo Stream testing in controller specs

### Guarding modal-only actions

`ensure_modal_frame_request` is defined in `ApplicationController` and redirects to the controller's `index` action when the request is not a Turbo Frame. Controllers only need to declare the callback:

```ruby
before_action :ensure_modal_frame_request, only: %i[new edit]
```

Spec:

```ruby
describe 'GET #new' do
  context 'with turbo frame request' do
    it 'returns 200' do
      @request.headers['Turbo-Frame'] = 'modal'
      get :new
      expect(response).to have_http_status(:ok)
    end
  end

  context 'without turbo frame request' do
    it 'redirects to index' do
      get :new
      expect(response).to redirect_to(namespace_models_path)
    end
  end
end
```

### Turbo Stream success responses

For modal create/update success, keep mutation actions thin. Do not load index collections in `create`/`update` just to render tables. Use Turbo Stream templates that clear the modal and refresh the current page:

```erb
<%= turbo_stream.update "modal", "" %>
<%= turbo_stream.refresh request_id: nil %>
```

`request_id: nil` is required because Turbo ignores refresh actions tagged with the current request id. Controller specs should assert status and media type; system specs should verify the refreshed browser-visible DOM.

```ruby
describe 'POST #create' do
  context 'when service succeeds (Turbo Stream)' do
    it 'responds with turbo stream' do
      post :create, params: params, as: :turbo_stream
      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq('text/vnd.turbo-stream.html')
    end
  end
end
```
