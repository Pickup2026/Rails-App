# Service Conventions

1. **Path** — `app/services/<namespace>/<verb>_<noun>.rb` (e.g. `app/services/authentication/login.rb`).
2. **Naming** — verb + noun **without** `Service` suffix. `Login` not `LoginService`; `LoadMetrics` not `LoadMetricsService`.
3. **Interface** — expose **only** `#call`. No additional public methods.
4. **No DB inserts** — receive already-persisted objects as arguments. Never call `create`, `save!`, or `update!` inside a service.
5. **Constructor injection** — pass dependencies via `initialize(...)`. Do not instantiate collaborators inside `#call`.
6. **Return consistency** — choose one pattern per service: `true/false`, an AR object, a `Data.define` struct, or raise on error.
7. **Result structs** — use `Data.define` for composite results. Example: `Admin::Dashboard::LoadMetrics::Result`.
8. **Not a service** — if the logic is trivial and belongs to the model as an instance method, keep it there.
9. **Controlled errors** — define `Error = Class.new(StandardError)` inside the service when failure must be explicit.
