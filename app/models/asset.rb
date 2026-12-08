class Asset < ApplicationRecord
  include UniqueNameAmongSiblings
  include Positioned

  belongs_to :category, inverse_of: :assets

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, length: { maximum: 100 }
  validates_name_unique_among_siblings parent: :category, siblings: :assets
  validates :target_percentage, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :invested_amount, :balance, :monthly_contribution, :target_price, :quantity,
    numericality: { greater_than_or_equal_to: 0 }
  positioned_within :category, siblings: :assets

  # Saldo atual - valor investido.
  def result
    balance - invested_amount
  end
end
