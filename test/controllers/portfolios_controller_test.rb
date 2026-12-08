require "test_helper"

class PortfoliosControllerTest < ActionDispatch::IntegrationTest
  setup { @portfolio = portfolios(:principal) }

  test "index lists portfolios and inline new form" do
    get portfolios_url
    assert_response :success
    assert_select "a.row_link", text: @portfolio.name
    assert_select "form.is_new input[placeholder='Nova carteira']"
  end

  test "show renders editor with categories, assets and row templates" do
    get portfolio_url(@portfolio)
    assert_response :success
    assert_select "input.category_name[value='Ações']"
    assert_select "input.asset_name[value='ITSA4']"
    assert_select "template input[name*='NEW_CATEGORY']"
    assert_select "template input[name*='NEW_ASSET']"
    assert_select ".badge", text: "2 ativos"
    assert_select ".asset_list button.drag_handle", 3
    assert_select "button.delete_button[aria-label='Excluir ITSA4']"
  end

  test "update reorders assets and saves invested amount" do
    patch portfolio_url(@portfolio), params: { portfolio: { categories_attributes: {
      "0" => { id: categories(:acoes).id, assets_attributes: {
        "0" => { id: assets(:itsa4).id, position: 2, invested_amount: 1234.5 },
        "1" => { id: assets(:wege3).id, position: 1 }
      } }
    } } }
    assert_redirected_to portfolio_url(@portfolio)
    assert_equal %w[WEGE3 ITSA4], categories(:acoes).assets.reload.map(&:name)
    assert_equal 1234.5, assets(:itsa4).reload.invested_amount
  end

  test "create redirects to editor" do
    assert_difference "Portfolio.count", 1 do
      post portfolios_url, params: { portfolio: { name: "Nova", total_value: 500 } }
    end
    assert_redirected_to portfolio_url(Portfolio.find_by!(name: "Nova"))
  end

  test "create invalid re-renders index" do
    assert_no_difference "Portfolio.count" do
      post portfolios_url, params: { portfolio: { name: "" } }
    end
    assert_response :unprocessable_content
    assert_select ".form_errors"
  end

  test "update everything in one request" do
    acoes = categories(:acoes)

    assert_difference -> { Category.count } => 1, -> { Asset.count } => 1 do
      patch portfolio_url(@portfolio), params: { portfolio: {
        total_value: 12000,
        categories_attributes: {
          "0" => { id: acoes.id, name: "Ações BR", assets_attributes: {
            "0" => { id: assets(:itsa4).id, _destroy: "1" },
            "1" => { name: "BBAS3", balance: 100 },
            "1733" => { name: "PETR4", balance: 50 }
          } },
          "17330001" => { name: "Exterior", target_percentage: 0 }
        }
      } }
    end
    assert_redirected_to portfolio_url(@portfolio)
    assert_equal 12000, @portfolio.reload.total_value
    assert_equal "Ações BR", acoes.reload.name
    assert_equal %w[WEGE3 BBAS3 PETR4], acoes.assets.pluck(:name)
  end

  test "update with duplicated asset names shows error" do
    patch portfolio_url(@portfolio), params: { portfolio: { categories_attributes: {
      "0" => { id: categories(:acoes).id, assets_attributes: { "0" => { name: "itsa4" } } }
    } } }
    assert_response :unprocessable_content
    assert_select ".form_errors li", "Nome do ativo \"itsa4\" já existe nesta categoria"
  end

  test "update invalid marks field" do
    patch portfolio_url(@portfolio), params: { portfolio: { total_value: -1 } }
    assert_response :unprocessable_content
    assert_select "input[name='portfolio[total_value]'][aria-invalid='true']"
  end

  test "show has only total and monthly contribution editable at portfolio level" do
    get portfolio_url(@portfolio)
    assert_select "h1", text: @portfolio.name
    assert_select "input[name='portfolio[name]']", 0
    assert_select "input[name='portfolio[description]']", 0
    assert_select ".topbar input[name='portfolio[total_value]']"
    assert_select ".topbar input[name='portfolio[monthly_contribution]']"
  end

  test "show renders stats and assets dialogs" do
    get portfolio_url(@portfolio)
    assert_select "dialog#stats_dialog .tile", minimum: 8
    assert_select "dialog#assets_dialog .ov_category", 2
    assert_select "dialog#assets_dialog .ov_asset", 3
  end

  test "update reorders categories" do
    patch portfolio_url(@portfolio), params: { portfolio: { categories_attributes: {
      "0" => { id: categories(:acoes).id, position: 2 },
      "1" => { id: categories(:renda_fixa).id, position: 1 }
    } } }
    assert_equal [ "Renda Fixa", "Ações" ], @portfolio.reload.categories.map(&:name)
  end

  test "destroy" do
    assert_difference -> { Portfolio.count } => -1, -> { Asset.count } => -3 do
      delete portfolio_url(@portfolio)
    end
    assert_redirected_to portfolios_url
  end
end
