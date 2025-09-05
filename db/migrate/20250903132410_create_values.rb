class CreateValues < ActiveRecord::Migration[8.0]
  def change
    create_table :values do |t|
      t.decimal :total_amount_to_invest
      t.decimal :percentage_of_asset_types

      t.timestamps
    end
  end
end
