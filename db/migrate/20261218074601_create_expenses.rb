class CreateExpenses < ActiveRecord::Migration[8.0]
  def change
    create_table :expenses do |t|
      t.string :category
      t.integer :amount, precision: 12, scale: 2, null: false
      t.date :date
      t.string :notes
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
    add_index :expenses, :date
    add_index :expenses, :category
  end
end
