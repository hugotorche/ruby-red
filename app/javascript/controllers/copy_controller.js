import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  copy() {
    const button = this.element
    const original = button.textContent
    navigator.clipboard.writeText(window.location.href).then(() => {
      button.textContent = "Copied"
      window.setTimeout(() => { button.textContent = original }, 1600)
    }).catch(() => {
      button.textContent = window.location.href
    })
  }
}
