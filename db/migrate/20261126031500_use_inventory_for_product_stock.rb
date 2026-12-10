class UseInventoryForProductStock < ActiveRecord::Migration[7.0]
  def up
    add_column :products, :availability_status, :string, null: false, default: "available"

    execute <<~SQL
      UPDATE products
      SET availability_status = 'coming_soon'
      WHERE stock_status = 'coming_soon'
    SQL

    execute <<~SQL
      INSERT INTO inventories (product_id, quantity, created_at, updated_at)
      SELECT products.id,
             CASE WHEN products.stock_status = 'instock' THEN 1 ELSE 0 END,
             CURRENT_TIMESTAMP,
             CURRENT_TIMESTAMP
      FROM products
      LEFT JOIN inventories ON inventories.product_id = products.id
      WHERE inventories.id IS NULL
    SQL

    remove_column :products, :stock_status
  end

  def down
    add_column :products, :stock_status, :string, null: false, default: "out_of_stock"

    execute <<~SQL
      UPDATE products
      SET stock_status = CASE
        WHEN availability_status = 'coming_soon' THEN 'coming_soon'
        WHEN EXISTS (
          SELECT 1 FROM inventories
          WHERE inventories.product_id = products.id AND inventories.quantity > 0
        ) THEN 'instock'
        ELSE 'out_of_stock'
      END
    SQL

    remove_column :products, :availability_status
  end
end