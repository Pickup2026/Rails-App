# frozen_string_literal: true

Rails.application.configure do
  config.good_job.preserve_job_records           = false
  config.good_job.retry_on_unhandled_error       = false
  config.good_job.on_thread_error                = ->(exception) { Rails.error.report(exception) }
  config.good_job.queues                         = "*"
  config.good_job.max_threads                    = Integer(ENV.fetch("GOOD_JOB_MAX_THREADS", 5))
  config.good_job.poll_interval                  = 30
  config.good_job.shutdown_timeout               = 25
  config.good_job.enable_cron                    = false
  config.good_job.cron                           = {}
  config.good_job.dashboard_default_locale       = :en
  config.good_job.dashboard_live_poll_enabled    = true
end

Rails.application.config.after_initialize do
  GoodJob::Engine.middleware.use(Rack::Auth::Basic) do |username, password|
    expected_user = Rails.application.credentials.dig(:good_job, :username).to_s
    expected_pass = Rails.application.credentials.dig(:good_job, :password).to_s
    ActiveSupport::SecurityUtils.secure_compare(expected_user, username.to_s) &
      ActiveSupport::SecurityUtils.secure_compare(expected_pass, password.to_s)
  end
end
