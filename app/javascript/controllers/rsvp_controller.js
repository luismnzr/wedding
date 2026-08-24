import { Controller } from "@hotwired/stimulus"

// Shows the party-size and dietary fields only once the guest says they are
// coming — a decline brings nobody, so those questions make no sense there.
export default class extends Controller {
  static targets = ["partyFields"]

  toggle(event) {
    const attending = event.params.attending === true || event.params.attending === "true"
    this.partyFieldsTarget.classList.toggle("hidden", !attending)
  }
}
