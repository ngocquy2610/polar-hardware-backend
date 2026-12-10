class Order < ApplicationRecord
  AVAILABLE_STATUS = %w[pending confirmed processing].freeze

  belongs_to :user
  belongs_to :address
  has_many :order_items, dependent: :restrict_with_error

  before_validation :calculate_totals

  enum :status, {
    pending: "pending",
    confirmed: "confirmed",
    processing: "processing",
    shipping: "shipping",
    delivered: "delivered",
    completed: "completed",
    cancelled: "cancelled",
    failed: "failed"
  }

  validates :order_items, length: { minimum: 1 }
  validate :address_belongs_to_user

  before_validation :set_shipping_address, on: :create
  before_validation :update_shipping_address, on: :update, if: :address_id_changed?

  private

  def address_belongs_to_user
    return if user.blank? || address.blank?
    return if address.user_id == user.id

    errors.add(:address, "must belong to the order user")
  end

  def calculate_totals
    self.subtotal = order_items.to_a.sum do |item|
      item.unit_price * item.quantity
    end

    self.total = subtotal + (shipping_fee || 0)
  end

  def update_shipping_address
    return unless AVAILABLE_STATUS.include?(status)
    return if address.blank?

    self.shipping_address = [
      address.street_line_1,
      address.ward,
      address.city
    ].compact_blank.join(", ")
    self.recipient_name = address.full_name
    self.recipient_phone = address.phone
  end

  def set_shipping_address
    return unless address

    self.shipping_address = [
      address.street_line_1,
      address.ward,
      address.city
    ].compact_blank.join(", ")
    self.recipient_name = address.full_name
    self.recipient_phone = address.phone
  end
end