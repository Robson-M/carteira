class Category < ApplicationRecord
  has_many :assets, autosave: true
  belongs_to :portfolio
  
  accepts_nested_attributes_for :assets, allow_destroy: true, reject_if: :all_blank
  
  
  # has_many :assets, dependent: :destroy
end
