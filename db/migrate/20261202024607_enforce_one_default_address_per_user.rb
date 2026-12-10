class EnforceOneDefaultAddressPerUser < ActiveRecord::Migration[7.0]
  def up
    execute "UPDATE addresses SET is_default = FALSE WHERE is_default IS NULL"

    change_column_default :addresses, :is_default, false
    change_column_null :addresses, :is_default, false

    add_index :addresses,
              :user_id,
              unique: true,
              where: "is_default = TRUE",
              name: "index_addresses_on_user_id_when_default"
  end

  def down
    remove_index :addresses, name: "index_addresses_on_user_id_when_default"

    change_column_null :addresses, :is_default, true
    change_column_default :addresses, :is_default, nil
  end
end