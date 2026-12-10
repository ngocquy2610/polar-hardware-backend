class Address < ApplicationRecord
  belongs_to :user

  has_many :orders

  validates :full_name, :phone, :street_line_1, :ward, :city, presence: true
  validates :is_default, inclusion: { in: [true, false] }


end
