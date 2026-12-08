# Ordem das categorias dentro da carteira (arrastar e soltar na tela).
class AddPositionToCategories < ActiveRecord::Migration[8.0]
  def up
    add_column :categories, :position, :integer, default: 0, null: false
    execute <<~SQL
      UPDATE categories SET position = ordered.row_number
      FROM (SELECT id, ROW_NUMBER() OVER (PARTITION BY portfolio_id ORDER BY id) AS row_number FROM categories) ordered
      WHERE categories.id = ordered.id
    SQL
    add_index :categories, %i[portfolio_id position]
  end

  def down
    remove_index :categories, %i[portfolio_id position]
    remove_column :categories, :position
  end
end
