class CreatePurchaseItems < ActiveRecord::Migration[8.0]
  def change
    create_table :purchase_items do |t|
      t.integer :quantity
      t.integer :unit_cost
      t.references :purchase, null: false, foreign_key: true
      t.references :variant, null: false, foreign_key: true
      t.integer :line_total

      t.timestamps
    end
  end
end
