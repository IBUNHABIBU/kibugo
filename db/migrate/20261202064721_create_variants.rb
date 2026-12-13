# db/migrate/XXXX_create_variants.rb
class CreateVariants < ActiveRecord::Migration[7.1]
  def change
    create_table :variants do |t|
      t.references :product, null: false, foreign_key: true
      t.string  :name, null: false              # "Two-way", "1.5mm", "9W"
      t.string  :sku                            # "SW-2W", "WR-2.5"
      t.string  :unit, null: false, default: "piece"  # piece, meter, roll

      t.decimal :cost_price,  precision: 10, scale: 2, null: false, default: 0
      t.decimal :sell_price,  precision: 10, scale: 2, null: false, default: 0

      t.decimal :stock_quantity, precision: 10, scale: 2, null: false, default: 0
      t.decimal :low_stock_threshold, precision: 10, scale: 2, null: false, default: 0

      t.timestamps
    end

    add_index :variants, :sku, unique: true
    add_index :variants, [:product_id, :name], unique: true
  end
end