# Carteira de exemplo. Rode com: bin/rails db:seed
portfolio = Portfolio.find_or_create_by!(name: "Carteira Exemplo") do |p|
  p.description = "Exemplo de carteira de longo prazo"
  p.total_value = 10_000
  p.monthly_contribution = 1_000
end

{
  "Ações" => [ 60, [ [ "ITSA4", 50 ], [ "WEGE3", 50 ] ] ],
  "Renda Fixa" => [ 40, [ [ "Tesouro Selic", 100 ] ] ]
}.each do |category_name, (percentage, assets)|
  category = portfolio.categories.find_or_create_by!(name: category_name) do |c|
    c.target_percentage = percentage
  end

  assets.each do |asset_name, asset_percentage|
    category.assets.find_or_create_by!(name: asset_name) do |a|
      a.target_percentage = asset_percentage
      a.invested_amount = 1_000
      a.balance = 1_100
    end
  end
end
