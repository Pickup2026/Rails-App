# Active Job + GoodJob Conventions

1. **Adapter** — GoodJob. **Never** Solid Queue, **never** Sidekiq.
2. **Startup** — runs alongside `bin/dev` via `Procfile.dev` (worker process).
3. **IDs only** — `perform` receives IDs (Integer), never full AR objects. Re-query the record inside the job.
4. **Naming** — `<Namespace>::<Noun>Job`. Example: `Infrastructure::PingJob`, `Kathy::SendResponseJob`.
5. **Location** — `app/jobs/<namespace>/<name>_job.rb`.
6. **Inheritance** — always `< ApplicationJob`.
7. **Queue** — declare `queue_as` explicitly (`:default`, `:critical`, `:low`).
8. **Idempotency** — jobs must be safe to retry. Use `find_by` rather than `find` when the record may no longer exist.
9. **Enqueue from services** — the service calls `MyJob.perform_later(object.id)`. Never enqueue directly from a controller.
10. **Spec matcher** — `expect(MyJob).to have_been_enqueued.with(id)`.

Example from the repo:
- `Infrastructure::PingJob` — test job that increments a class-level counter.
