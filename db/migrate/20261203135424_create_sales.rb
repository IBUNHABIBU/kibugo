class CreateSales < ActiveRecord::Migration[8.0]
  def change
    create_table :sales do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :total
      t.string :payment_method

      t.timestamps
    end
  end
end
