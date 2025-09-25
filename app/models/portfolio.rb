class Portfolio < ApplicationRecord
    has_many :categories, autosave: true

    accepts_nested_attributes_for :categories, allow_destroy: true, reject_if: :all_blank
    # has_many :categories, dependent: :destroy
end
