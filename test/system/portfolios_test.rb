require "application_system_test_case"

class PortfoliosTest < ApplicationSystemTestCase
  test "create a portfolio and edit categories and assets on the same page" do
    visit portfolios_url
    fill_in "Nome", with: "Aposentadoria"
    click_on "Criar carteira"

    assert_text "Carteira criada"
    fill_in "Valor a investir", with: "7044"

    click_on "Adicionar categoria"
    within all("section.category").last do
      find("input.category_name").fill_in with: "Ações"
      find("input[name$='[target_percentage]']", match: :first).fill_in with: "35"
      click_on "Adicionar ativo"
      all("input.asset_name").last.fill_in with: "BBAS3"
      click_on "Adicionar ativo"
      all("input.asset_name").last.fill_in with: "VALE3"
      click_on "Adicionar ativo"
      all(".delete_button").last.click # remove a linha nova vazia
      assert_selector ".badge", text: "2 ativos"
    end

    click_on "Salvar"
    assert_text "Alterações salvas"

    portfolio = Portfolio.find_by!(name: "Aposentadoria")
    assert_equal 7044, portfolio.total_value
    assert_equal %w[BBAS3 VALE3], portfolio.categories.sole.assets.pluck(:name)

    find("button[aria-label='Excluir BBAS3']").click
    click_on "Salvar"
    assert_text "Alterações salvas"
    assert_equal %w[VALE3], portfolio.categories.sole.assets.reload.pluck(:name)
  end

  test "allocated value follows the percentage and stays editable" do
    visit portfolio_url(portfolios(:principal))

    within find("section.category", text: "2 ativos", match: :first) do
      find("input[name$='[target_percentage]']", match: :first).fill_in with: "25"
      assert_equal "2500.00", find("input[name$='[allocated_value]']").value

      find("input[name$='[allocated_value]']").fill_in with: "2600"
    end
    click_on "Salvar"
    assert_text "Alterações salvas"

    category = categories(:acoes).reload
    assert_equal 25, category.target_percentage
    assert_equal 2600, category.allocated_value
  end

  test "reorder assets with the drag handle using the keyboard" do
    visit portfolio_url(portfolios(:principal))

    find("button[aria-label^='Mover WEGE3']").send_keys(:up)
    click_on "Salvar"
    assert_text "Alterações salvas"

    assert_equal %w[WEGE3 ITSA4], categories(:acoes).assets.reload.map(&:name)
  end

  test "reorder assets by dragging" do
    visit portfolio_url(portfolios(:principal))

    find("button[aria-label^='Mover WEGE3']").drag_to(find("button[aria-label^='Mover ITSA4']"), html5: true)
    click_on "Salvar"
    assert_text "Alterações salvas"

    assert_equal %w[WEGE3 ITSA4], categories(:acoes).assets.reload.map(&:name)
  end

  test "reorder categories with the keyboard" do
    visit portfolio_url(portfolios(:principal))

    find("button[aria-label^='Mover categoria Renda Fixa']").send_keys(:up)
    assert_text "Alterações não salvas"
    click_on "Salvar"
    assert_text "Alterações salvas"

    assert_equal [ "Renda Fixa", "Ações" ], portfolios(:principal).categories.reload.map(&:name)
  end

  test "open and close the stats and assets windows" do
    visit portfolio_url(portfolios(:principal))

    click_on "Estatísticas"
    within "dialog#stats_dialog" do
      assert_text(/visão geral/i)
      assert_text(/maiores posições/i)
      click_on "Fechar"
    end
    assert_no_selector "dialog#stats_dialog[open]"

    click_on "Ativos"
    within "dialog#assets_dialog" do
      assert_text "TESOURO SELIC"
      assert_text "A investir"
    end
    find("body").send_keys(:escape)
    assert_no_selector "dialog#assets_dialog[open]"
  end

  test "highlights update while editing" do
    visit portfolio_url(portfolios(:principal))

    assert_selector "[data-portfolio-target='invested']", text: /9\.600,00/
    find("input[aria-label='Investido']", match: :first).fill_in with: "3500"
    assert_selector "[data-portfolio-target='invested']", text: /10\.600,00/
  end

  test "delete a portfolio from the list" do
    visit portfolios_url
    accept_confirm { click_on "Excluir Carteira Principal" }
    assert_text "excluída"
    assert_equal 0, Portfolio.count
  end
end
