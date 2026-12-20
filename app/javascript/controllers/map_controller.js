import { Controller } from "@hotwired/stimulus"
import "leaflet-css"

export default class extends Controller {
  static values = { points: Array }

  async connect() {
    const points = this.pointsValue.filter((point) => point.latitude && point.longitude)
    if (points.length === 0) {
      this.element.hidden = true
      return
    }

    const { default: L } = await import("leaflet")
    this.map = L.map(this.element, { scrollWheelZoom: false }).setView([points[0].latitude, points[0].longitude], 13)
    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution: "&copy; OpenStreetMap"
    }).addTo(this.map)

    const bounds = []
    points.forEach((point) => {
      const latlng = [point.latitude, point.longitude]
      bounds.push(latlng)
      L.circleMarker(latlng, {
        radius: 11,
        color: "#1c2430",
        weight: 3,
        fillColor: "#c8102e",
        fillOpacity: 1
      }).addTo(this.map).bindPopup(`<strong>${escapeHtml(point.name)}</strong><br>${escapeHtml(point.note || "")}`)
    })

    if (bounds.length === 1) {
      this.map.setView(bounds[0], 14)
    } else {
      this.map.fitBounds(bounds, { padding: [28, 28], maxZoom: 15 })
    }

    requestAnimationFrame(() => this.map.invalidateSize())
  }

  disconnect() {
    if (this.map) {
      this.map.remove()
      this.map = null
    }
  }
}

function escapeHtml(value) {
  return String(value).replace(/[&<>"']/g, (character) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    "\"": "&quot;",
    "'": "&#39;"
  }[character]))
}
