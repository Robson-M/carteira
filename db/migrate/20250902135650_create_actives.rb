class CreateActives < ActiveRecord::Migration[8.0]
  def change
    create_table :actives do |t|
      t.string :asset_name
      t.string :asset_type
      t.decimal :value_invested_per_asset

      t.timestamps
    end
  end
end
