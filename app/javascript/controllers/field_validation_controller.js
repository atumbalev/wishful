import { Controller } from "@hotwired/stimulus"

// Shows the browser's own validation message (required, type=email, pattern,
// minlength…) in the <small> right after a field, without waiting for submit.
//
// Connects to data-controller="field-validation". On a field:
//   data-action="change->field-validation#validate input->field-validation#validate"
// followed by <small data-field-validation-message hidden></small>
export default class extends Controller {
  validate(event) {
    const field = event.target
    const message = field.nextElementSibling
    if (!message?.hasAttribute("data-field-validation-message")) return

    if (field.validity.valid) {
      this.show(field, message, "")
    } else if (event.type === "change" || !message.hidden) {
      // Don't nag mid-typing: show the message once the user leaves the field,
      // then keep it updated live until the field is valid
      this.show(field, message, this.messageFor(field))
    }
  }

  // The browser's generic pattern message ("Please match the format requested.")
  // doesn't say what format, so use the field's title for that case
  messageFor(field) {
    if (field.validity.patternMismatch && field.title) return field.title
    return field.validationMessage
  }

  show(field, message, text) {
    message.textContent = text
    message.hidden = text === ""

    // Pico colours `[aria-invalid=true] + small` red, same as server errors
    if (text) {
      field.setAttribute("aria-invalid", "true")
    } else {
      field.removeAttribute("aria-invalid")
    }
  }
}
