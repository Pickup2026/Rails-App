# frozen_string_literal: true

module Infrastructure
  class PingJob < ApplicationJob
    @pings = 0

    class << self
      attr_accessor :pings
    end

    def perform
      self.class.pings += 1
    end
  end
end
