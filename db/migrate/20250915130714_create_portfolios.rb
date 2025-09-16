class CreatePortfolios < ActiveRecord::Migration[8.0]
  def change
    create_table :portfolios do |t|
      t.decimal :total_investment_value
      t.decimal :monthly_total_contribution

      t.timestamps
    end
  end
end
