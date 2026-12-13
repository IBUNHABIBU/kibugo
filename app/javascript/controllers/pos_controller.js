// app/javascript/controllers/pos_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["variantSelect", "priceInput"]

  connect() {
    this.updatePrice()
  }

  updatePrice() {
    const select = this.variantSelectTarget
    const opt = select.options[select.selectedIndex]
    const price = opt?.dataset?.price
    if (price) this.priceInputTarget.value = price
  }
}