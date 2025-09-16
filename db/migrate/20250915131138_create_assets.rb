class CreateAssets < ActiveRecord::Migration[8.0]
  def change
    create_table :assets do |t|
      t.string :asset_name
      t.decimal :investment_amount
      t.decimal :monthly_contribution_per_asset
      t.references :category, null: false, foreign_key: true

      t.timestamps
    end
  end
end
