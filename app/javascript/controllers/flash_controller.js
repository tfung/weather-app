import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="flash"
export default class extends Controller {
  static targets = ["message"]

  connect() {
    // Auto-dismiss flash messages after 5 seconds
    this.timeout = setTimeout(() => {
      this.dismiss()
    }, 5000)
  }

  disconnect() {
    if (this.timeout) {
      clearTimeout(this.timeout)
    }
  }

  dismiss() {
    this.messageTargets.forEach(message => {
      message.style.transition = "opacity 0.3s ease-out"
      message.style.opacity = "0"
      setTimeout(() => {
        message.remove()
      }, 300)
    })
  }
}

