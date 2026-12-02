// app/javascript/controllers/sidebar_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["drawer"]

  connect() {
    // Bind once, store on instance — so disconnect() can remove the same reference
    this.boundCloseOnEscape = this.closeOnEscape.bind(this)
    document.addEventListener("keydown", this.boundCloseOnEscape)
  }

  disconnect() {
    if (this.boundCloseOnEscape) {
      document.removeEventListener("keydown", this.boundCloseOnEscape)
    }
    document.body.classList.remove("overflow-hidden")
  }

  open() {
    if (!this.hasDrawerTarget) return
    this.drawerTarget.classList.remove("hidden")
    document.body.classList.add("overflow-hidden")
  }

  close() {
    if (!this.hasDrawerTarget) return
    this.drawerTarget.classList.add("hidden")
    document.body.classList.remove("overflow-hidden")
  }

  toggle() {
    if (!this.hasDrawerTarget) return
    this.drawerTarget.classList.contains("hidden") ? this.open() : this.close()
  }

  closeOnNavigate(event) {
    if (event.target.closest("a")) this.close()
  }

  closeOnEscape(event) {
    if (event.key === "Escape") this.close()
  }
}