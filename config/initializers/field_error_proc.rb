# By default Rails wraps fields with validation errors in <div class="field_with_errors">.
# We mark invalid fields with aria-invalid instead (which Pico.css styles), so render fields unwrapped.
Rails.application.config.action_view.field_error_proc = proc { |html_tag, _instance| html_tag }
