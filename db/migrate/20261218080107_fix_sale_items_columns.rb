class FixSaleItemsColumns < ActiveRecord::Migration[7.1]
  def up
    # Jaza NULL kwanza
    execute "UPDATE sale_items SET quantity = 0 WHERE quantity IS NULL"
    execute "UPDATE sale_items SET unit_price = 0 WHERE unit_price IS NULL"

    add_column :sale_items, :line_total, :decimal, precision: 12, scale: 2, null: false, default: 0
    change_column :sale_items, :quantity,   :decimal, precision: 10, scale: 2, null: false, default: 0
    change_column :sale_items, :unit_price, :decimal, precision: 10, scale: 2, null: false, default: 0

    # Hesabu line_total kwa data iliyopo
    execute "UPDATE sale_items SET line_total = quantity * unit_price"
  end

  def down
    remove_column :sale_items, :line_total
    change_column :sale_items, :quantity,   :integer
    change_column :sale_items, :unit_price, :integer
  end
end