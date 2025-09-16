class Category < ApplicationRecord
  validates :category_name, presence: true

  belongs_to :portfolio
  has_many :assets, dependent: :destroy
  accepts_nested_attributes_for :assets
end
