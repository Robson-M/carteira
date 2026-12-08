import { Controller } from "@hotwired/stimulus"

// Reordena itens de uma lista arrastando pela alça (ícone de pontinhos)
// ou com as setas ↑/↓ do teclado quando a alça está focada.
// Ao final, grava a ordem (1, 2, 3…) nos campos [data-sortable-position] de cada item
// e dispara "<identificador>:sorted".
//
// <section data-controller="sortable"
//          data-action="dragstart->sortable#start dragover->sortable#over drop->sortable#drop dragend->sortable#end">
//   <div data-sortable-target="list">
//     <div data-sortable-item>
//       <input type="hidden" data-sortable-position>
//       <button type="button" data-action="pointerdown->sortable#grab keydown->sortable#key">⠿</button>
//     </div>
//   </div>
// </section>
export default class extends Controller {
  static targets = ["list"]

  connect() {
    this.renumber()
  }

  // Só a alça torna a linha arrastável, para não atrapalhar a seleção de texto nos campos.
  grab(event) {
    const item = this.itemFor(event.target)
    if (!item) return

    item.draggable = true
    document.addEventListener("pointerup", () => { if (item !== this.dragged) item.draggable = false }, { once: true })
  }

  start(event) {
    const item = this.itemFor(event.target)
    if (!item?.draggable) return

    this.dragged = item
    event.dataTransfer.effectAllowed = "move"
    event.dataTransfer.setData("text/plain", "")
    requestAnimationFrame(() => item.classList.add("is_dragging"))
  }

  over(event) {
    if (!this.dragged) return

    event.preventDefault()
    event.dataTransfer.dropEffect = "move"

    const target = this.itemFor(event.target)
    if (!target || target === this.dragged) return

    const { top, height } = target.getBoundingClientRect()
    const after = event.clientY > top + height / 2
    this.listTarget.insertBefore(this.dragged, after ? target.nextSibling : target)
  }

  drop(event) {
    if (this.dragged) event.preventDefault()
  }

  end() {
    if (!this.dragged) return

    this.dragged.classList.remove("is_dragging")
    this.dragged.draggable = false
    this.dragged = null
    this.renumber()
    this.dispatch("sorted")
  }

  key(event) {
    if (!["ArrowUp", "ArrowDown"].includes(event.key)) return

    const item = this.itemFor(event.target)
    if (!item) return
    event.preventDefault()

    const items = this.items
    const index = items.indexOf(item)
    if (event.key === "ArrowUp" && index > 0) {
      this.listTarget.insertBefore(item, items[index - 1])
    } else if (event.key === "ArrowDown" && index < items.length - 1) {
      this.listTarget.insertBefore(item, items[index + 1].nextSibling)
    }
    event.target.focus()
    this.renumber()
    this.dispatch("sorted")
  }

  renumber() {
    this.items.forEach((item, index) => {
      const field = item.querySelector(":scope > [data-sortable-position]")
      if (field) field.value = index + 1
    })
  }

  get items() {
    return Array.from(this.listTarget.children).filter((element) => element.matches("[data-sortable-item]"))
  }

  // Item desta lista que contém o elemento (sobe pelos itens de listas aninhadas,
  // ex.: um ativo dentro de uma categoria quando a lista é de categorias).
  itemFor(element) {
    let item = element.closest("[data-sortable-item]")
    while (item && item.parentElement !== this.listTarget) {
      item = item.parentElement?.closest("[data-sortable-item]")
    }
    return item
  }
}
