# frozen_string_literal: true

require "rails_helper"

RSpec.describe ApplicationController do
  describe "#ensure_modal_frame_request" do
    let(:controller) { described_class.new }

    it "returns true when turbo_frame_request? is truthy" do
      allow(controller).to receive(:turbo_frame_request?).and_return(true)
      allow(controller).to receive(:redirect_to)

      controller.send(:ensure_modal_frame_request)
      expect(controller).not_to have_received(:redirect_to)
    end

    it "calls redirect_to with action: :index when turbo_frame_request? is falsy" do
      allow(controller).to receive(:turbo_frame_request?).and_return(false)
      allow(controller).to receive(:redirect_to)

      controller.send(:ensure_modal_frame_request)
      expect(controller).to have_received(:redirect_to).with(action: :index)
    end
  end
end
