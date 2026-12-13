# db/migrate/XXXX_create_products.rb
class CreateProducts < ActiveRecord::Migration[7.1]
  def change
    create_table :products do |t|
      t.string     :name, null: false
      t.string     :brand
      t.references :category, null: false, foreign_key: true   # ← hii ndio

      t.timestamps
    end

    add_index :products, :name
  end
end