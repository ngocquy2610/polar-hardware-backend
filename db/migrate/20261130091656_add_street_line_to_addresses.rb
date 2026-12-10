class AddStreetLineToAddresses < ActiveRecord::Migration[7.0]
  def change
    add_column :addresses, :street_line_1, :string, null: false
  end
end
