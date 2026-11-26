class CreateCartItems < ActiveRecord::Migration[7.0]
  def change
    create_table :cart_items do |t|
      t.references :cart, null: false, foreign_key: true, index: false
      t.references :product, null: false, foreign_key: true, index: false
      t.integer :quantity, null: false

      t.timestamps
    end

    add_index :cart_items, [:cart_id, :product_id], unique: true,
              name: "index_cart_items_on_cart_and_product"

    add_check_constraint :cart_items, "quantity > 0",
                         name: "cart_items_quantity_positive"
  end
end