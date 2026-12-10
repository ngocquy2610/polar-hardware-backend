class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product

  validates :product_id, uniqueness: { scope: :cart_id }
  validates :quantity, presence: true, numericality: { greater_than: 0 }

  validate :check_available_product

  private

  def check_available_product
    available_quantity = product&.inventory&.quantity

    if available_quantity.nil?
      errors.add(:product, "inventory not found")
    elsif quantity.to_i > available_quantity
      errors.add(:quantity, "exceeds available stock (#{available_quantity})")
    end
  end
end