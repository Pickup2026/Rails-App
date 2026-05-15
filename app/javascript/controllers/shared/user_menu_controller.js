import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel"]

  connect() {
    this._outside = this._outside.bind(this)
    this._esc = this._esc.bind(this)
  }

  disconnect() {
    this._removeListeners()
  }

  toggle() {
    this.panelTarget.hidden ? this._open() : this._close()
  }

  _open() {
    this.panelTarget.hidden = false
    document.addEventListener("click", this._outside)
    document.addEventListener("keydown", this._esc)
  }

  _close() {
    this.panelTarget.hidden = true
    this._removeListeners()
  }

  _removeListeners() {
    document.removeEventListener("click", this._outside)
    document.removeEventListener("keydown", this._esc)
  }

  _outside(e) {
    if (!this.element.contains(e.target)) this._close()
  }

  _esc(e) {
    if (e.key === "Escape") this._close()
  }
}
