import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const saved = localStorage.getItem("pickup-theme") || localStorage.getItem("kodim-theme") || "light"
    this.setTheme(saved)
  }

  toggle() {
    const current = document.documentElement.dataset.theme || "light"
    const next = current === "light" ? "dark" : "light"
    this.setTheme(next)
  }

  setTheme(theme) {
    document.documentElement.dataset.theme = theme
    localStorage.setItem("pickup-theme", theme)
  }
}
