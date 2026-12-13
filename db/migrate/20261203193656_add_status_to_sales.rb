# db/migrate/XXXX_add_status_to_sales.rb
class AddStatusToSales < ActiveRecord::Migration[7.1]
  def change
    add_column :sales, :status, :string, null: false, default: "draft"
    add_index :sales, :status
  end
end