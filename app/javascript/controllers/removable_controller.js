import { Controller } from "@hotwired/stimulus"

// Botão de excluir de uma linha (ativo) ou bloco (categoria) de nested form.
// - Registro novo (sem campo _destroy): some da tela na hora.
// - Registro salvo: alterna o _destroy (excluído ao salvar) e a classe "is_marked",
//   permitindo desfazer antes de salvar.
// Dispara "removable:changed" para quem precisa recalcular totais.
export default class extends Controller {
  static targets = ["destroyField", "button"]

  toggle(event) {
    event.preventDefault()

    if (!this.hasDestroyFieldTarget) {
      const parent = this.element.parentElement
      this.element.remove()
      this.dispatch("changed", { target: parent })
      return
    }

    const marked = !this.isMarked
    this.destroyFieldTarget.value = marked ? "1" : "0"
    this.element.classList.toggle("is_marked", marked)
    if (this.hasButtonTarget) {
      this.buttonTarget.setAttribute("aria-pressed", marked)
      this.buttonTarget.title = marked ? "Desfazer exclusão" : this.buttonTarget.dataset.title
    }
    this.dispatch("changed")
  }

  get isMarked() {
    return ["1", "true"].includes(this.destroyFieldTarget.value)
  }
}
