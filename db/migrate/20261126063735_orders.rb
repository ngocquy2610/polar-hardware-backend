class Orders < ActiveRecord::Migration[7.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, default: "pending"
      t.string :recipient_name, null: false
      t.string :recipient_phone, null: false, limit: 15
      t.text :shipping_address, null: false
      t.decimal :subtotal, precision: 15, scale: 2, null: false
      t.decimal :shipping_fee, precision: 15, scale: 2, null: false, default: 0
      t.decimal :total, precision: 15, scale: 2, null: false

      t.timestamps
    end

    add_check_constraint :orders, "subtotal >= 0",
                         name: "orders_subtotal_non_negative"
    add_check_constraint :orders, "shipping_fee >= 0",
                         name: "orders_shipping_fee_non_negative"
    add_check_constraint :orders, "total >= 0",
                         name: "orders_total_non_negative"
  end
end