class Inventories < ActiveRecord::Migration[7.0]
  def change
    create_table :inventories do |t|
      t.references :product, null: false, unique: true, foreign_key: true
      t.integer :quantity, null: false, default: 0

      t.timestamps
    end
  end
end
