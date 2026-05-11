# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Infrastructure::PingJob, type: :job do
  describe 'adapter wiring' do
    it 'uses GoodJob as the ActiveJob queue adapter' do
      expect(ActiveJob::Base.queue_adapter).to be_a(ActiveJob::QueueAdapters::GoodJobAdapter)
    end

    it 'runs inline in the test environment' do
      expect(Rails.application.config.good_job.execution_mode).to eq(:inline)
    end
  end

  describe '#perform' do
    it 'executes immediately when enqueued in test mode' do
      expect { described_class.perform_later }
        .to change { Infrastructure::PingJob.pings }.by(1)
    end

    it 'is enqueueable on the default queue' do
      job = described_class.new
      expect(job.queue_name).to eq('default')
    end
  end
end
