import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkboxAll", "checkboxRow", "row", "actionMenu"]

  connect() {
    this._onClickOutside = this._closeIfClickedOutside.bind(this)
    document.addEventListener("click", this._onClickOutside)
  }

  disconnect() {
    document.removeEventListener("click", this._onClickOutside)
  }

  toggleAll() {
    const checked = this.checkboxAllTarget.checked
    this.checkboxRowTargets.forEach(cb => {
      cb.checked = checked
      cb.closest("tr").classList.toggle("ui-datatable__row--selected", checked)
    })
  }

  toggleRow(event) {
    const row = event.target.closest("tr")
    row.classList.toggle("ui-datatable__row--selected", event.target.checked)
    this.checkboxAllTarget.indeterminate = this.someChecked && !this.allChecked
    this.checkboxAllTarget.checked = this.allChecked
  }

  submitForm() {
    this.element.closest("form")?.requestSubmit()
  }

  closeOtherMenus(event) {
    if (!event.target.open) return

    this.actionMenuTargets.forEach(menu => {
      if (menu !== event.target) menu.open = false
    })
  }

  _closeIfClickedOutside(event) {
    const openMenu = this.actionMenuTargets.find(menu => menu.open)
    if (!openMenu) return

    if (!openMenu.contains(event.target)) {
      openMenu.open = false
    }
  }

  get allChecked()  { return this.checkboxRowTargets.every(cb => cb.checked) }
  get someChecked() { return this.checkboxRowTargets.some(cb => cb.checked) }
}
