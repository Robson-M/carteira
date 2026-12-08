require "test_helper"

class PortfolioTest < ActiveSupport::TestCase
  test "fixture is valid" do
    assert portfolios(:principal).valid?
  end

  test "requires name" do
    assert_not Portfolio.new(name: "").valid?
  end

  test "rejects negative values" do
    portfolio = Portfolio.new(name: "X", total_value: -1)
    assert_not portfolio.valid?
    assert portfolio.errors.of_kind?(:total_value, :greater_than_or_equal_to)
  end

  test "sums category percentages" do
    assert_equal 100, portfolios(:principal).categories_percentage_sum
  end

  test "destroying removes categories and assets" do
    assert_difference -> { Category.count } => -2, -> { Asset.count } => -3 do
      portfolios(:principal).destroy
    end
  end

  test "nested attributes ignore blank rows and create named ones" do
    portfolio = portfolios(:principal)
    category = categories(:acoes)

    assert_difference -> { Category.count } => 1, -> { Asset.count } => 1 do
      portfolio.update!(categories_attributes: [
        { id: category.id, assets_attributes: [ { name: "BBAS3", target_percentage: 10 }, { name: "" } ] },
        { name: "FIIs", target_percentage: 0 },
        { name: "", target_percentage: 0 }
      ])
    end
  end

  test "nested attributes destroy marked assets" do
    category = categories(:acoes)

    assert_difference "Asset.count", -1 do
      portfolios(:principal).update!(categories_attributes: [
        { id: category.id, assets_attributes: [ { id: assets(:itsa4).id, _destroy: "1" } ] }
      ])
    end
  end

  test "category names must be unique" do
    portfolio = portfolios(:principal)
    portfolio.categories.build(name: " ações ")
    assert_not portfolio.valid?
    assert_includes portfolio.errors.full_messages, "Nome da categoria \"ações\" já existe nesta carteira"
  end

  test "normalizes name whitespace" do
    assert_equal "Minha Carteira", Portfolio.new(name: "  Minha   Carteira ").name
  end
end
