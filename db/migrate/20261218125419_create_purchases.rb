class CreatePurchases < ActiveRecord::Migration[8.0]
  def change
    create_table :purchases do |t|
      t.references :user, null: false, foreign_key: true
      t.references :supplier, null: false, foreign_key: true
      t.date :date
      t.integer :total, default: 0, null: false
      t.string :notes

      t.timestamps
    end

    add_index :purchases, :date
  end
end
