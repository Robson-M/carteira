import { Controller } from "@hotwired/stimulus"

// Abre/fecha janelas <dialog> em tela cheia.
// Abrir:  <button data-action="overlay#open" data-overlay-id-param="stats_dialog">
// Fechar: botão com data-action="overlay#close", tecla Esc ou clique fora do painel.
export default class extends Controller {
  open(event) {
    const dialog = document.getElementById(event.params.id)
    if (!dialog) return

    dialog.showModal()
    document.documentElement.classList.add("overlay_open")
    dialog.addEventListener("close", () => document.documentElement.classList.remove("overlay_open"), { once: true })
  }

  close(event) {
    event.target.closest("dialog")?.close()
  }

  closeOnBackdrop(event) {
    if (event.target === event.currentTarget) event.currentTarget.close()
  }
}
