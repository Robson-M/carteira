require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "percentage must be between 0 and 100" do
    category = categories(:acoes)
    category.target_percentage = 101
    assert_not category.valid?
  end

  test "sums asset percentages" do
    assert_equal 100, categories(:acoes).assets_percentage_sum
  end

  test "asset names must be unique inside the category (case insensitive)" do
    category = categories(:acoes)
    asset = category.assets.build(name: "wege3")
    assert_not asset.valid?
    assert asset.errors.of_kind?(:name, :taken)
  end

  test "same asset can exist in different categories" do
    asset = categories(:renda_fixa).assets.build(name: "ITSA4")
    assert asset.save
  end

  test "database rejects duplicated names in the same category" do
    assert_raises(ActiveRecord::RecordNotUnique) do
      Asset.insert!({ category_id: categories(:acoes).id, name: "Itsa4" })
    end
  end

  test "database rejects percentages above 100" do
    assert_raises(ActiveRecord::StatementInvalid) do
      categories(:acoes).update_column(:target_percentage, 150)
    end
  end

  test "totals ignore assets marked for destruction" do
    category = categories(:acoes)
    assert_equal 5700, category.invested_total
    assert_equal 6000, category.balance_total
    assert_equal 300, category.result_total

    category.assets.find { |asset| asset.name == "WEGE3" }.mark_for_destruction
    assert_equal 2500, category.invested_total
  end

  test "assets are ordered by position" do
    assets(:itsa4).update!(position: 5)
    assert_equal %w[WEGE3 ITSA4], categories(:acoes).assets.reload.map(&:name)
  end

  test "new category goes to the end of the portfolio" do
    category = portfolios(:principal).categories.create!(name: "FIIs")
    assert_equal 3, category.position
  end
end
