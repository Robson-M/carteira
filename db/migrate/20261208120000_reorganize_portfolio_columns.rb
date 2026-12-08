# Padroniza nomes de colunas (sem prefixo redundante da tabela), define
# precisão para valores monetários/percentuais, defaults e NOT NULL.
# Usa rename_column para preservar os dados já cadastrados.
class ReorganizePortfolioColumns < ActiveRecord::Migration[8.0]
  MONEY   = { precision: 15, scale: 2 }.freeze
  PERCENT = { precision: 5, scale: 2 }.freeze
  QTY     = { precision: 15, scale: 4 }.freeze

  def up
    # portfolios
    rename_column :portfolios, :name_portfolio, :name
    rename_column :portfolios, :description_portfolio, :description
    rename_column :portfolios, :total_investment_value, :total_value
    rename_column :portfolios, :monthly_total_contribution, :monthly_contribution
    change_column :portfolios, :description, :text

    # categories
    rename_column :categories, :category_name, :name
    rename_column :categories, :category_percentage, :target_percentage
    rename_column :categories, :allocated, :allocated_value
    remove_column :categories, :value # duplicava "allocated" e não era usada

    # assets
    rename_column :assets, :asset_name, :name
    rename_column :assets, :investment_amount, :balance
    rename_column :assets, :monthly_contribution_per_asset, :monthly_contribution
    rename_column :assets, :target_value, :target_price
    rename_column :assets, :amount_asset, :quantity
    rename_column :assets, :percentage_asset, :target_percentage

    # nomes obrigatórios
    execute "UPDATE portfolios SET name = 'Carteira ' || id WHERE name IS NULL OR name = ''"
    execute "UPDATE categories SET name = 'Categoria ' || id WHERE name IS NULL OR name = ''"
    execute "UPDATE assets SET name = 'Ativo ' || id WHERE name IS NULL OR name = ''"
    %i[portfolios categories assets].each { |t| change_column_null t, :name, false }

    # numéricos: precisão, default 0 e NOT NULL (NULLs existentes viram 0)
    numeric_columns.each do |table, columns|
      columns.each do |column, opts|
        change_column table, column, :decimal, **opts, default: 0
        change_column_null table, column, false, 0
      end
    end
  end

  def down
    numeric_columns.each do |table, columns|
      columns.each_key do |column|
        change_column_null table, column, true
        change_column table, column, :decimal, precision: nil, scale: nil, default: nil
      end
    end
    %i[portfolios categories assets].each { |t| change_column_null t, :name, true }

    rename_column :assets, :target_percentage, :percentage_asset
    rename_column :assets, :quantity, :amount_asset
    rename_column :assets, :target_price, :target_value
    rename_column :assets, :monthly_contribution, :monthly_contribution_per_asset
    rename_column :assets, :balance, :investment_amount
    rename_column :assets, :name, :asset_name

    add_column :categories, :value, :decimal
    rename_column :categories, :allocated_value, :allocated
    rename_column :categories, :target_percentage, :category_percentage
    rename_column :categories, :name, :category_name

    change_column :portfolios, :description, :string
    rename_column :portfolios, :monthly_contribution, :monthly_total_contribution
    rename_column :portfolios, :total_value, :total_investment_value
    rename_column :portfolios, :description, :description_portfolio
    rename_column :portfolios, :name, :name_portfolio
  end

  private

  def numeric_columns
    {
      portfolios: { total_value: MONEY, monthly_contribution: MONEY },
      categories: { target_percentage: PERCENT, allocated_value: MONEY, monthly_contribution: MONEY },
      assets: {
        balance: MONEY, monthly_contribution: MONEY, target_price: MONEY,
        quantity: QTY, target_percentage: PERCENT
      }
    }
  end
end
