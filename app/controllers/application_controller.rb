class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern, unless: :any_browser_allowed?

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private
    # Public pages override this to let in every browser. (allow_browser registers
    # an anonymous callback, so it can't be skipped with skip_before_action.)
    def any_browser_allowed?
      false
    end
end
