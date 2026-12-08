import { Controller } from "@hotwired/stimulus"

// Destaques do topo da carteira atualizados enquanto se edita
// (investido, saldo, resultado, falta investir, soma dos % das categorias)
// e aviso de "alterações não salvas".
const currency = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" })
const decimal = new Intl.NumberFormat("pt-BR", { maximumFractionDigits: 2 })

export default class extends Controller {
  static targets = ["total", "monthly", "invested", "progress", "progressBar", "balance", "result",
                    "resultPercentage", "remaining", "months", "categoriesSum", "counts", "savebar"]

  connect() {
    this.refresh()
  }

  changed() {
    this.refresh()
    if (this.hasSavebarTarget) this.savebarTarget.classList.add("is_dirty")
  }

  refresh() {
    const categories = Array.from(this.element.querySelectorAll("section.category"))
      .filter((category) => !category.classList.contains("is_marked"))
    const rows = categories.flatMap((category) => Array.from(category.querySelectorAll("[data-asset-row]")))
      .filter((row) => !row.classList.contains("is_marked"))
    const sum = (elements, selector) =>
      elements.reduce((acc, element) => acc + this.number(element.querySelector(selector)), 0)

    const total = this.number(this.hasTotalTarget ? this.totalTarget : null)
    const invested = sum(rows, '[data-sum="invested"]')
    const balance = sum(rows, '[data-sum="balance"]')
    const result = balance - invested
    const categoriesSum = sum(categories, '[data-category-target="percentage"]')
    const progress = total > 0 ? invested / total * 100 : 0

    this.setText("invested", currency.format(invested))
    this.setText("progress", total > 0 ? `${decimal.format(progress)}% do valor a investir` : "defina o valor a investir")
    if (this.hasProgressBarTarget) this.progressBarTarget.style.width = `${Math.min(progress, 100)}%`
    this.setText("balance", currency.format(balance))
    this.setText("result", currency.format(result))
    this.setText("resultPercentage", invested > 0 ? `${result >= 0 ? "+" : ""}${decimal.format(result / invested * 100)}%` : "—")
    const remaining = Math.max(total - invested, 0)
    const monthly = this.number(this.hasMonthlyTarget ? this.monthlyTarget : null)
    this.setText("remaining", currency.format(remaining))
    this.setText("months", this.monthsText(remaining, monthly))
    this.setText("counts", `${this.plural(categories.length, "categoria", "categorias")} · ${this.plural(rows.length, "ativo", "ativos")}`)
    this.setText("categoriesSum", `${decimal.format(categoriesSum)}%`)

    if (this.hasResultTarget) {
      this.resultTarget.classList.toggle("positive", result > 0)
      this.resultTarget.classList.toggle("negative", result < 0)
    }
    if (this.hasCategoriesSumTarget) {
      this.categoriesSumTarget.closest(".highlight")?.classList
        .toggle("is_warning", categories.length > 0 && Math.abs(categoriesSum - 100) > 0.001)
    }
  }

  monthsText(remaining, monthly) {
    if (remaining <= 0) return "valor a investir atingido"
    if (monthly <= 0) return "defina o aporte mensal"
    const months = Math.ceil(remaining / monthly)
    return `≈ ${this.plural(months, "mês", "meses")} de aporte`
  }

  plural(count, singular, plural) {
    return `${count} ${count === 1 ? singular : plural}`
  }

  setText(target, text) {
    const key = `has${target.charAt(0).toUpperCase()}${target.slice(1)}Target`
    if (this[key]) this[`${target}Target`].textContent = text
  }

  number(input) {
    const value = parseFloat(input?.value)
    return Number.isFinite(value) ? value : 0
  }
}
