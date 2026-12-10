class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  before_validation :set_product_name_and_sku, on: :create

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }

  private

  def set_product_name_and_sku
    return if product.blank?

    self.product_name = product.name
    self.sku = product.sku if sku.blank?
  end
end