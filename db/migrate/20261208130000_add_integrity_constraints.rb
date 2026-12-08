# Reforça a hierarquia Portfolio -> Categories -> Assets direto no banco:
# - nomes únicos dentro do nível pai (sem diferenciar maiúsculas/minúsculas);
# - valores não negativos e percentuais entre 0 e 100;
# - exclusão em cascata pelas foreign keys.
class AddIntegrityConstraints < ActiveRecord::Migration[8.0]
  CHECKS = {
    portfolios: { total_value: :money, monthly_contribution: :money },
    categories: { target_percentage: :percent, allocated_value: :money, monthly_contribution: :money },
    assets: {
      balance: :money, monthly_contribution: :money, target_price: :money,
      quantity: :money, target_percentage: :percent
    }
  }.freeze

  def up
    normalize_existing_data

    remove_foreign_key :categories, :portfolios
    add_foreign_key :categories, :portfolios, on_delete: :cascade
    remove_foreign_key :assets, :categories
    add_foreign_key :assets, :categories, on_delete: :cascade

    remove_index :categories, :portfolio_id
    add_index :categories, "portfolio_id, lower(name)", unique: true, name: "index_categories_on_portfolio_and_name"
    remove_index :assets, :category_id
    add_index :assets, "category_id, lower(name)", unique: true, name: "index_assets_on_category_and_name"

    each_check do |table, column, kind|
      expression = kind == :percent ? "#{column} BETWEEN 0 AND 100" : "#{column} >= 0"
      add_check_constraint table, expression, name: "#{table}_#{column}_check"
    end
  end

  def down
    each_check { |table, column, _| remove_check_constraint table, name: "#{table}_#{column}_check" }

    remove_index :assets, name: "index_assets_on_category_and_name"
    add_index :assets, :category_id
    remove_index :categories, name: "index_categories_on_portfolio_and_name"
    add_index :categories, :portfolio_id

    remove_foreign_key :assets, :categories
    add_foreign_key :assets, :categories
    remove_foreign_key :categories, :portfolios
    add_foreign_key :categories, :portfolios
  end

  private

  def each_check
    CHECKS.each { |table, columns| columns.each { |column, kind| yield table, column, kind } }
  end

  # Ajusta dados antigos (de antes das validações) para não violarem as novas regras.
  def normalize_existing_data
    each_check do |table, column, kind|
      value = kind == :percent ? "LEAST(GREATEST(#{column}, 0), 100)" : "GREATEST(#{column}, 0)"
      execute "UPDATE #{table} SET #{column} = #{value}"
    end

    %i[portfolios categories assets].each { |table| execute "UPDATE #{table} SET name = btrim(name)" }

    { categories: :portfolio_id, assets: :category_id }.each do |table, parent|
      execute <<~SQL
        UPDATE #{table} t SET name = t.name || ' (' || t.id || ')'
        FROM #{table} other
        WHERE other.#{parent} = t.#{parent} AND lower(other.name) = lower(t.name) AND other.id < t.id
      SQL
    end
  end
end
