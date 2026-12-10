class FixAddressNulls < ActiveRecord::Migration[7.0]
  def change
    change_column_null :addresses, :full_name, false
    change_column_null :addresses, :phone, false
    change_column_null :addresses, :ward, false
    change_column_null :addresses, :city, false
  end
end
