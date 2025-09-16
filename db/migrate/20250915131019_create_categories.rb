class CreateCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :categories do |t|
      t.string :category_name
      t.decimal :category_percentage
      t.decimal :allocated
      t.decimal :value
      t.decimal :monthly_contribution
      t.references :portfolio, null: false, foreign_key: true

      t.timestamps
    end
  end
end
