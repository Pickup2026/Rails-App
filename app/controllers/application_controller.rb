class ApplicationController < ActionController::Base
  include Pagy::Method

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private

  def ensure_modal_frame_request
    redirect_to action: :index unless turbo_frame_request?
  end

  def record_not_found
    head :not_found
  end
end
