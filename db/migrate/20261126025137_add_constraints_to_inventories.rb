class AddConstraintsToInventories < ActiveRecord::Migration[7.0]
  def up
    remove_index :inventories, name: "index_inventories_on_product_id" if index_exists?(:inventories, :product_id)
    add_index :inventories, :product_id, unique: true unless index_exists?(:inventories, :product_id, unique: true)

    add_foreign_key :inventories, :products unless foreign_key_exists?(:inventories, :products)
    unless inventory_quantity_constraint_exists?
      add_check_constraint :inventories,
                           "quantity >= 0",
                           name: "inventories_quantity_non_negative"
    end
  end

  def down
    if inventory_quantity_constraint_exists?
      remove_check_constraint :inventories, name: "inventories_quantity_non_negative"
    end
    remove_foreign_key :inventories, :products if foreign_key_exists?(:inventories, :products)

    remove_index :inventories, :product_id if index_exists?(:inventories, :product_id, unique: true)
    add_index :inventories, :product_id unless index_exists?(:inventories, :product_id)
  end

  private

  def inventory_quantity_constraint_exists?
    connection.check_constraints(:inventories).any? do |constraint|
      constraint.name == "inventories_quantity_non_negative"
    end
  end
end