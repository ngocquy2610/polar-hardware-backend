class CreateAddresses < ActiveRecord::Migration[7.0]
  def change
    create_table :addresses do |t|
      t.references :user, null: false, foreign_key: true
      t.string :full_name
      t.string :phone
      t.string :ward
      t.string :city
      t.boolean :is_default

      t.timestamps
    end
  end
end
