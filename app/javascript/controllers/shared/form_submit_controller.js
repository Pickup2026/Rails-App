import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["submit", "submitLabel", "spinner"]
  static values = { loadingLabel: { type: String, default: "Cargando…" } }

  connect() {
    this.originalLabel = this.submitLabelTarget.textContent
    this.element.addEventListener("turbo:submit-end", (event) => {
      if (!event.detail.success) this.#reset()
    })
  }

  handleSubmit() {
    this.submitTarget.disabled = true
    this.submitLabelTarget.textContent = this.loadingLabelValue
    this.spinnerTarget.hidden = false
  }

  #reset() {
    this.submitTarget.disabled = false
    this.submitLabelTarget.textContent = this.originalLabel
    this.spinnerTarget.hidden = true
  }
}
