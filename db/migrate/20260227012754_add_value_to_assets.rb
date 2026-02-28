class AddValueToAssets < ActiveRecord::Migration[8.0]
  def change
    add_column :assets, :target_value, :decimal
  end
end
