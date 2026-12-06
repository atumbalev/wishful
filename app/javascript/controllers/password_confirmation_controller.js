import { Controller } from "@hotwired/stimulus"

const MISMATCH = "Passwords don't match"

// Connects to data-controller="password-confirmation"
export default class extends Controller {
  static targets = ["password", "confirmation", "message"]

  // Runs on every keystroke (input) and when a field is left (change).
  check(event) {
    const password = this.passwordTarget.value
    const confirmation = this.confirmationTarget.value
    const mismatch = confirmation !== "" && password !== confirmation

    // Tells the browser the field is invalid: blocks submit and triggers :user-invalid
    this.confirmationTarget.setCustomValidity(mismatch ? MISMATCH : "")

    if (!mismatch) {
      this.showMessage("")
    } else if (event.type === "change" || !this.messageTarget.hidden) {
      // Don't nag mid-typing: show the message once the user leaves the field,
      // then keep it updated live until the passwords match
      this.showMessage(MISMATCH)
    }
  }

  showMessage(text) {
    this.messageTarget.textContent = text
    this.messageTarget.hidden = text === ""

    // Pico colours `[aria-invalid=true] + small` red, same as server errors
    if (text) {
      this.confirmationTarget.setAttribute("aria-invalid", "true")
    } else {
      this.confirmationTarget.removeAttribute("aria-invalid")
    }
  }
}
