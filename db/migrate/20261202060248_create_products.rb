class CreateProducts < ActiveRecord::Migration[8.0]
  def change
    create_table :products do |t|
      t.string :name
      t.string :brand
      t.string :category

      t.timestamps
    end
    add_index :products, :category
    add_index :products, :name
  end
end
