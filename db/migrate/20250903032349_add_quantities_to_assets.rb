class AddQuantitiesToAssets < ActiveRecord::Migration[8.0]
  def change
    add_column :actives, :amount_of_assets, :decimal
    add_column :actives, :target_value, :decimal
    add_column :actives, :deadline_to_purchase, :date
    add_column :actives, :fees_and_costs, :decimal
  end
end
