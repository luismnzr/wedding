import { Controller } from "@hotwired/stimulus"

// Toggles a password input between type="password" and type="text".
// Wrap the input and button in an element with data-controller="password-visibility".
export default class extends Controller {
  static targets = ["input", "iconShow", "iconHide"]

  toggle() {
    const hidden = this.inputTarget.type === "password"
    this.inputTarget.type = hidden ? "text" : "password"
    this.iconShowTarget.classList.toggle("hidden", hidden)
    this.iconHideTarget.classList.toggle("hidden", !hidden)
  }
}
