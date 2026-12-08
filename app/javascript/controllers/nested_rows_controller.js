import { Controller } from "@hotwired/stimulus"

// Adiciona linhas de um nested form (categorias e ativos) sem recarregar a página.
//
// <div data-controller="nested-rows" data-nested-rows-placeholder-value="NEW_ASSET">
//   <div data-nested-rows-target="container">...linhas...</div>
//   <template data-nested-rows-target="template">...linha nova com NEW_ASSET no índice...</template>
//   <button type="button" data-action="nested-rows#add">+ Ativo</button>
// </div>
//
// Dispara "nested-rows:added" (detail.row) depois de inserir.
export default class extends Controller {
  static targets = ["container", "template"]
  static values = { placeholder: String }

  add(event) {
    event.preventDefault()

    const index = `${Date.now()}${Math.floor(Math.random() * 1000)}`
    const html = this.templateTarget.innerHTML.replaceAll(this.placeholderValue, index)
    this.containerTarget.insertAdjacentHTML("beforeend", html)

    const row = this.containerTarget.lastElementChild
    row?.querySelector("input[type=text]")?.focus()
    this.dispatch("added", { detail: { row } })
  }
}
