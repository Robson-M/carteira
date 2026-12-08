class Category < ApplicationRecord
  include UniqueNameAmongSiblings
  include Positioned

  belongs_to :portfolio, inverse_of: :categories
  has_many :assets, -> { order(:position, :id) }, dependent: :destroy, inverse_of: :category

  accepts_nested_attributes_for :assets, allow_destroy: true, reject_if: :blank_new_row?

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, length: { maximum: 100 }
  validates_name_unique_among_siblings parent: :portfolio, siblings: :categories
  positioned_within :portfolio, siblings: :categories
  validates :target_percentage, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :allocated_value, :monthly_contribution, numericality: { greater_than_or_equal_to: 0 }

  def active_assets
    assets.reject(&:marked_for_destruction?)
  end

  def assets_percentage_sum = active_assets.sum(&:target_percentage)
  def invested_total = active_assets.sum(&:invested_amount)
  def balance_total = active_assets.sum(&:balance)
  def result_total = balance_total - invested_total
end
