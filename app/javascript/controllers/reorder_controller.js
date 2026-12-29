import { Controller } from "@hotwired/stimulus"
import Sortable from "sortablejs"

export default class extends Controller {
  static values = { url: String }

  connect() {
    this.sortable = Sortable.create(this.element, {
      handle: ".order-handle",
      filter: "button:not(.order-handle), a, input, textarea, select",
      preventOnFilter: false,
      animation: 150,
      delay: 140,
      delayOnTouchOnly: true,
      touchStartThreshold: 4,
      forceFallback: true,
      fallbackOnBody: true,
      swapThreshold: 0.65,
      ghostClass: "place-ghost",
      chosenClass: "place-chosen",
      dragClass: "place-drag",
      onEnd: () => this.save()
    })
  }

  disconnect() {
    if (this.sortable) {
      this.sortable.destroy()
      this.sortable = null
    }
  }

  async save() {
    const ids = [ ...this.element.querySelectorAll("[data-place-id]") ].map((item) => item.dataset.placeId)
    const body = new FormData()
    ids.forEach((id) => body.append("place_ids[]", id))

    const token = document.querySelector("meta[name='csrf-token']")
    const response = await fetch(this.urlValue, {
      method: "PATCH",
      headers: {
        "X-CSRF-Token": token ? token.content : "",
        Accept: "text/html"
      },
      body
    })

    if (response.redirected) {
      window.Turbo.visit(response.url)
    } else if (!response.ok) {
      window.location.reload()
    }
  }
}
