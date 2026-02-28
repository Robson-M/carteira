class AddInfoToportfolios < ActiveRecord::Migration[8.0]
  def change
    add_column :portfolios, :name_portfolio, :string
    add_column :portfolios, :description_portfolio, :string
  end
end
