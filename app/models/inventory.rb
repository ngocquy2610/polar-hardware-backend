class Inventory < ApplicationRecord
  belongs_to :product

  validates :quantity, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :product_id, uniqueness: true
  
  scope :in_stock, -> { where("quantity > ?", 0) }
  scope :out_of_stock, -> { where(quantity: 0) }
end