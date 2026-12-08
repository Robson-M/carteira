# Estatísticas da carteira, calculadas a partir dos valores preenchidos
# (categorias e ativos já carregados em memória; ignora os marcados para exclusão).
class Portfolio::Stats
  CategoryRow = Data.define(:category, :target_percentage, :current_percentage, :allocated, :invested,
                            :balance, :result, :result_percentage, :monthly_contribution, :assets_count) do
    def deviation = current_percentage && current_percentage - target_percentage
  end

  AssetRow = Data.define(:asset, :category, :invested, :balance, :result, :result_percentage, :portfolio_percentage)

  attr_reader :portfolio

  def initialize(portfolio)
    @portfolio = portfolio
  end

  def categories = portfolio.active_categories
  def assets = categories.flat_map(&:active_assets)

  def target_value = portfolio.total_value
  def monthly_contribution = portfolio.monthly_contribution

  def invested = assets.sum(&:invested_amount)
  def balance = assets.sum(&:balance)
  def result = balance - invested
  def result_percentage = percentage_of(result, invested)

  def remaining_to_invest = [ target_value - invested, 0 ].max
  def progress_percentage = percentage_of(invested, target_value)

  # Meses de aporte para chegar ao valor a investir.
  def months_to_target
    return 0 if remaining_to_invest.zero?
    return if monthly_contribution.zero?

    (remaining_to_invest / monthly_contribution).ceil
  end

  def categories_count = categories.size
  def assets_count = assets.size
  def categories_percentage_sum = categories.sum(&:target_percentage)
  def allocated_total = categories.sum(&:allocated_value)
  def categories_monthly_total = categories.sum(&:monthly_contribution)
  def assets_monthly_total = assets.sum(&:monthly_contribution)

  def category_rows
    @category_rows ||= categories.map do |category|
      CategoryRow.new(
        category:,
        target_percentage: category.target_percentage,
        current_percentage: percentage_of(category.balance_total, balance),
        allocated: category.allocated_value,
        invested: category.invested_total,
        balance: category.balance_total,
        result: category.result_total,
        result_percentage: percentage_of(category.result_total, category.invested_total),
        monthly_contribution: category.monthly_contribution,
        assets_count: category.active_assets.size
      )
    end
  end

  def asset_rows
    @asset_rows ||= categories.flat_map do |category|
      category.active_assets.map do |asset|
        AssetRow.new(
          asset:, category:,
          invested: asset.invested_amount,
          balance: asset.balance,
          result: asset.result,
          result_percentage: percentage_of(asset.result, asset.invested_amount),
          portfolio_percentage: percentage_of(asset.balance, balance)
        )
      end
    end
  end

  def largest_positions(limit = 5)
    asset_rows.select { |row| row.balance.positive? }.max_by(limit, &:balance)
  end

  def best_results(limit = 3)
    with_result_percentage.max_by(limit, &:result_percentage).select { |row| row.result_percentage.positive? }
  end

  def worst_results(limit = 3)
    with_result_percentage.min_by(limit, &:result_percentage).select { |row| row.result_percentage.negative? }
  end

  # Inconsistências entre o que foi planejado e o que foi preenchido.
  def alerts
    list = []
    if categories.any? && categories_percentage_sum != 100
      list << "As porcentagens das categorias somam #{format_percent(categories_percentage_sum)} (deveriam somar 100%)."
    end
    categories.each do |category|
      next if category.active_assets.empty? || category.assets_percentage_sum == 100

      list << "Os %Ideal dos ativos de #{category.name} somam #{format_percent(category.assets_percentage_sum)}."
    end
    if allocated_total.positive? && allocated_total != target_value
      list << "A soma dos valores alocados nas categorias (#{format_money(allocated_total)}) " \
              "é diferente do valor a investir (#{format_money(target_value)})."
    end
    if categories_monthly_total.positive? && categories_monthly_total != monthly_contribution
      list << "A soma dos aportes das categorias (#{format_money(categories_monthly_total)}) " \
              "é diferente do aporte mensal da carteira (#{format_money(monthly_contribution)})."
    end
    list
  end

  private

  def with_result_percentage
    asset_rows.reject { |row| row.result_percentage.nil? }
  end

  def percentage_of(part, whole)
    return if whole.zero?

    (part * 100 / whole).round(2)
  end

  def format_percent(value) = ActiveSupport::NumberHelper.number_to_percentage(value, precision: 2, strip_insignificant_zeros: true)
  def format_money(value) = ActiveSupport::NumberHelper.number_to_currency(value)
end
