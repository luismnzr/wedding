import { Controller } from "@hotwired/stimulus"

// Counts down to the ceremony. Each unit gets its own target so the invitation
// can lay them out as separate cards.
export default class extends Controller {
  static values = { deadline: String }
  static targets = ["days", "hours", "minutes", "seconds", "passed"]

  connect() {
    this.update()
    this.timer = setInterval(() => this.update(), 1000)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  update() {
    const diff = new Date(this.deadlineValue) - new Date()

    if (diff <= 0) {
      clearInterval(this.timer)
      if (this.hasPassedTarget) this.passedTarget.classList.remove("hidden")
      this.element.querySelectorAll("[data-countdown-units]").forEach((el) => el.classList.add("hidden"))
      return
    }

    const seconds = Math.floor(diff / 1000)
    this.set("days", Math.floor(seconds / 86400))
    this.set("hours", Math.floor((seconds % 86400) / 3600))
    this.set("minutes", Math.floor((seconds % 3600) / 60))
    this.set("seconds", seconds % 60)
  }

  set(unit, value) {
    const target = `${unit}Target`
    if (this[`has${unit.charAt(0).toUpperCase()}${unit.slice(1)}Target`]) {
      this[target].textContent = String(value).padStart(2, "0")
    }
  }
}
