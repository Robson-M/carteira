require "test_helper"

class Portfolio::StatsTest < ActiveSupport::TestCase
  setup do
    @portfolio = Portfolio.includes(categories: :assets).find(portfolios(:principal).id)
    @stats = @portfolio.stats
  end

  # Fixtures: total 10.000, aporte 1.000
  #   Ações (60%, alocado 6.000):   ITSA4 inv 2.500 saldo 3.000 | WEGE3 inv 3.200 saldo 3.000
  #   Renda Fixa (40%, aloc 4.000): Tesouro inv 3.900 saldo 4.000
  test "totals" do
    assert_equal 9600, @stats.invested
    assert_equal 10_000, @stats.balance
    assert_equal 400, @stats.result
    assert_equal 4.17, @stats.result_percentage
    assert_equal 400, @stats.remaining_to_invest
    assert_equal 96, @stats.progress_percentage
    assert_equal 1, @stats.months_to_target
    assert_equal 3, @stats.assets_count
  end

  test "category rows" do
    acoes = @stats.category_rows.first
    assert_equal "Ações", acoes.category.name
    assert_equal 60, acoes.current_percentage
    assert_equal 0, acoes.deviation
    assert_equal 300, acoes.result
  end

  test "rankings" do
    assert_equal "Tesouro Selic", @stats.largest_positions.first.asset.name
    assert_equal 3, @stats.largest_positions.size
    assert_equal "ITSA4", @stats.best_results.first.asset.name
    assert_equal [ "WEGE3" ], @stats.worst_results.map { |row| row.asset.name }
  end

  test "no alerts when everything adds up" do
    assert_empty @stats.alerts
  end

  test "alerts when percentages do not add up" do
    @portfolio.categories.first.target_percentage = 50
    assert_match "somam 90%", Portfolio::Stats.new(@portfolio).alerts.first
  end

  test "handles empty portfolio" do
    stats = Portfolio.new(name: "Vazia").stats
    assert_nil stats.result_percentage
    assert_nil stats.progress_percentage
    assert_equal 0, stats.months_to_target
  end
end
