class Product < ApplicationRecord
  before_validation :generate_slug
  after_create :create_initial_inventory

  belongs_to :category
  belongs_to :brand

  has_many :product_specifications, dependent: :destroy
  has_many :cart_items, dependent: :restrict_with_error
  has_many :order_items, dependent: :restrict_with_error
  has_one :inventory, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true
  validates :sku, presence: true
  validates :description, length: {maximum:200}

  validates :price, presence: true, numericality: { greater_than_or_equal_to: 0 }

  enum :availability_status, {
    available: "available",
    coming_soon: "coming_soon"
  }

  enum :status, {
    active: "active",
    inactive: "inactive"
  }

  def stock_quantity
    inventory&.quantity || 0
  end

  def stock_status
    return "coming_soon" if coming_soon?

    stock_quantity.positive? ? "instock" : "out_of_stock"
  end

  private

  def generate_slug
    return if slug.present? || name.blank?

    base_slug = name.parameterize if slug.blank? && name.present?
    # parameterize to nomalize string "Polar Keyboard" to "polar-keyboard"
    candidate_slug = base_slug
    count = 1

    while Product.where.not(id: id).exists?(slug: candidate_slug)
      # where not id: id to remove current product out of checking
      candidate_slug = "#{base_slug}-#{count}"
      count += 1
    end

    self.slug = candidate_slug
  end

  def create_initial_inventory
    create_inventory!(quantity: 0)
  end
end