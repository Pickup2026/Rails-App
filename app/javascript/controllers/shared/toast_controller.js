import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { duration: { type: Number, default: 5000 } }

  connect() {
    if (this.durationValue > 0) {
      this.timeout = setTimeout(() => this.close(), this.durationValue)
    }
  }

  disconnect() {
    if (this.timeout) clearTimeout(this.timeout)
  }

  close(event) {
    if (event) event.preventDefault()
    this.element.remove()
  }
}
