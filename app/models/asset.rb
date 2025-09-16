class Asset < ApplicationRecord
  validates :asset_name, presence: true

  belongs_to :category
end
