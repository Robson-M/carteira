class Portfolio < ApplicationRecord
  has_many :categories, -> { order(:position, :id) }, dependent: :destroy, inverse_of: :portfolio
  has_many :assets, through: :categories

  accepts_nested_attributes_for :categories, allow_destroy: true, reject_if: :blank_new_row?

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, length: { maximum: 100 }
  validates :total_value, :monthly_contribution, numericality: { greater_than_or_equal_to: 0 }

  def active_categories
    categories.reject(&:marked_for_destruction?)
  end

  def categories_percentage_sum
    active_categories.sum(&:target_percentage)
  end

  def stats
    @stats ||= Portfolio::Stats.new(self)
  end
end
