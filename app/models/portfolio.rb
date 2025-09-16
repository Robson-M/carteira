class Portfolio < ApplicationRecord
     validates :total_investment_value, presence: true

    has_many :categories, dependent: :destroy
    accepts_nested_attributes_for :categories
end
