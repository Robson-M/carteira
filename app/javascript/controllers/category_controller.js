import { Controller } from "@hotwired/stimulus"

// Bloco de uma categoria na página da carteira:
// - ao mudar a porcentagem, recalcula o "Alocado" (valor total da carteira × %),
//   que continua editável à mão;
// - mantém atualizados a quantidade de ativos e os totais (investido, saldo, resultado, Σ %ideal).
const currency = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" })
const decimal = new Intl.NumberFormat("pt-BR", { maximumFractionDigits: 2 })

export default class extends Controller {
  static targets = ["percentage", "allocated", "count", "invested", "balance", "result", "idealSum"]

  connect() {
    this.refresh()
  }

  recalculateAllocated() {
    const total = this.number(document.getElementById("portfolio_total_value"))
    const percentage = this.number(this.percentageTarget)
    this.allocatedTarget.value = (total * percentage / 100).toFixed(2)

    this.allocatedTarget.classList.remove("just_updated")
    requestAnimationFrame(() => this.allocatedTarget.classList.add("just_updated"))
  }

  refresh() {
    const rows = Array.from(this.element.querySelectorAll("[data-asset-row]"))
      .filter((row) => !row.classList.contains("is_marked"))
    const sum = (field) => rows.reduce((acc, row) => acc + this.number(row.querySelector(`[data-sum="${field}"]`)), 0)

    const invested = sum("invested")
    const balance = sum("balance")
    const result = balance - invested
    const ideal = sum("ideal")

    if (this.hasCountTarget) this.countTarget.textContent = `${rows.length} ${rows.length === 1 ? "ativo" : "ativos"}`
    if (this.hasInvestedTarget) this.investedTarget.textContent = currency.format(invested)
    if (this.hasBalanceTarget) this.balanceTarget.textContent = currency.format(balance)
    if (this.hasResultTarget) {
      this.resultTarget.textContent = currency.format(result)
      this.resultTarget.classList.toggle("positive", result > 0)
      this.resultTarget.classList.toggle("negative", result < 0)
    }
    if (this.hasIdealSumTarget) {
      this.idealSumTarget.textContent = `Σ %Ideal: ${decimal.format(ideal)}%`
      this.idealSumTarget.classList.toggle("warning", rows.length > 0 && Math.abs(ideal - 100) > 0.001)
    }
  }

  number(input) {
    const value = parseFloat(input?.value)
    return Number.isFinite(value) ? value : 0
  }
}
