import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["messages", "message"]

  connect() {
    this.scrollToBottom()
  }

  messageTargetConnected() {
    this.scrollToBottom()
  }

  showPendingMessage(event) {
    const submission = event.detail.formSubmission
    const content = submission.body.get("message[content]")

    if (typeof content !== "string" || !content.trim()) return

    this.clearPendingMessage()
    this.pendingSubmission = submission

    const message = document.createElement("div")
    message.id = "pending_user_message"
    message.classList.add("chat-message", "chat-message-user")

    const bubble = document.createElement("div")
    bubble.classList.add("chat-user-bubble")

    const paragraph = document.createElement("p")
    paragraph.textContent = content
    paragraph.style.whiteSpace = "pre-wrap"

    bubble.appendChild(paragraph)
    message.appendChild(bubble)

    this.messagesTarget.appendChild(message)
    this.scrollToBottom()

    const input = submission.formElement.querySelector('[name="message[content]"]')

    if (input) {
      input.value = ""
      input.readOnly = true
    }
  }

  finishSubmission(event) {
    const submission = event.detail.formSubmission

    if (submission !== this.pendingSubmission) return

    const input = submission.formElement.querySelector('[name="message[content]"]')

    if (input) {
      input.readOnly = false
    }

    if (!event.detail.success) {
      this.clearPendingMessage()

      if (input) {
        input.value = submission.body.get("message[content]")
      }
    }

    this.pendingSubmission = null
  }

  clearPendingMessage() {
    this.element.querySelector("#pending_user_message")?.remove()
  }

  scrollToBottom() {
    if (this.hasMessagesTarget) {
      this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
    }
  }
}
