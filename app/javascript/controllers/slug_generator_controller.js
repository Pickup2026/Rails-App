import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["name", "slug"]
  static values = { touched: Boolean }

  generate() {
    if (this.touchedValue) return

    const slug = this.parameterize(this.nameTarget.value)
    this.slugTarget.value = slug
  }

  touch() {
    this.touchedValue = true
  }

  parameterize(str) {
    return str
      .toLowerCase()
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .replace(/[^a-z0-9]+/g, "-")
      .replace(/^-|-$/g, "")
  }
}
