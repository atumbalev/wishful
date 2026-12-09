import { Controller } from "@hotwired/stimulus"

// The share dialog (app/views/wishlists/_share.html.erb). The popover itself
// opens/closes natively; this adds copy, the native share sheet, and reopening
// the dialog after the server created a link (redirect to ?share=open).
export default class extends Controller {
  static targets = ["dialog", "source", "copyIcon", "copiedIcon", "copyLabel", "nativeButton"]
  static values = { url: String, title: String }

  connect() {
    if (this.hasNativeButtonTarget && navigator.share) this.nativeButtonTarget.hidden = false

    const url = new URL(window.location.href)
    if (url.searchParams.get("share") === "open") {
      this.dialogTarget.showPopover()
      // Drop the param so a reload doesn't reopen it. Through Turbo's history,
      // so Turbo's idea of the current URL (snapshot cache, refreshes) matches
      url.searchParams.delete("share")
      if (window.Turbo) {
        window.Turbo.navigator.history.replace(url)
      } else {
        history.replaceState(history.state, "", url)
      }
    }
  }

  async copy() {
    try {
      await navigator.clipboard.writeText(this.urlValue)
      this.showCopied()
    } catch {
      // The clipboard API needs HTTPS (or localhost): select the text instead
      this.select()
      this.setLabel(this.isApple ? "Press ⌘C" : "Press Ctrl+C")
    }
  }

  async native() {
    try {
      await navigator.share({ title: this.titleValue, url: this.urlValue })
    } catch {
      // The user closed the share sheet: nothing to do
    }
  }

  select() {
    this.sourceTarget.select()
  }

  showCopied() {
    this.copyIconTarget.hidden = true
    this.copiedIconTarget.hidden = false
    this.setLabel("Copied")
  }

  // Shows a message on the button, then puts it back to "Copy" after a few seconds
  setLabel(text) {
    this.copyLabelTarget.textContent = text

    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.copyIconTarget.hidden = false
      this.copiedIconTarget.hidden = true
      this.copyLabelTarget.textContent = "Copy"
    }, 3000)
  }

  get isApple() {
    return /Mac|iPhone|iPad/.test(navigator.platform || navigator.userAgent)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
