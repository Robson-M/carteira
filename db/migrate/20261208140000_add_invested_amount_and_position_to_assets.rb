# invested_amount: quanto foi investido no ativo (custo), separado do saldo atual.
# position: ordem do ativo dentro da categoria (arrastar e soltar na tela).
class AddInvestedAmountAndPositionToAssets < ActiveRecord::Migration[8.0]
  def up
    add_column :assets, :invested_amount, :decimal, precision: 15, scale: 2, default: 0, null: false
    add_check_constraint :assets, "invested_amount >= 0", name: "assets_invested_amount_check"

    add_column :assets, :position, :integer, default: 0, null: false
    execute <<~SQL
      UPDATE assets SET position = ordered.row_number
      FROM (SELECT id, ROW_NUMBER() OVER (PARTITION BY category_id ORDER BY id) AS row_number FROM assets) ordered
      WHERE assets.id = ordered.id
    SQL
    add_index :assets, %i[category_id position]
  end

  def down
    remove_index :assets, %i[category_id position]
    remove_column :assets, :position
    remove_check_constraint :assets, name: "assets_invested_amount_check"
    remove_column :assets, :invested_amount
  end
end
