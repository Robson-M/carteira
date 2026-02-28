class AddPercentageAndAmountToAssets < ActiveRecord::Migration[8.0]
  def change
    add_column :assets, :percentage_asset, :decimal
    add_column :assets, :amount_asset, :decimal
  end
end
