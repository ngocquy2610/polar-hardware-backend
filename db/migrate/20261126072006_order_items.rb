class OrderItems < ActiveRecord::Migration[7.0]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true, index: false
      t.references :product, null: false, foreign_key: true, index: false
      t.string :product_name, null: false
      t.string :sku, null: false
      t.decimal :unit_price, precision: 15, scale: 2, null: false
      t.integer :quantity, null: false

      t.timestamps
    end

    add_index :order_items, [:order_id, :product_id], unique: true,
              name: "index_order_items_on_order_and_product"

    add_check_constraint :order_items, "quantity > 0",
                         name: "order_items_quantity_positive"
    add_check_constraint :order_items, "unit_price >= 0",
                         name: "order_items_unit_price_non_negative"
  end
end