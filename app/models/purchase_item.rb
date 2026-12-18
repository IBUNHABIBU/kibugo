# app/models/purchase_item.rb
class PurchaseItem < ApplicationRecord
  belongs_to :purchase
  belongs_to :variant

  validates :quantity, numericality: { greater_than: 0 }
  validates :unit_cost, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_line_total

  after_commit :apply_stock_change, on: %i[create update destroy]

  private

  def set_line_total
    self.line_total = quantity.to_d * unit_cost.to_d if quantity && unit_cost
  end

  def apply_stock_change
    if destroyed?
      variant.update!(stock_quantity: variant.stock_quantity - quantity.to_d)
    else
      # Kama item ilibadilishwa (quantity/unit_cost), tunahitaji kuhesabu upya
      # Kwa urahisi, tunaongeza quantity mpya na kupunguza ya zamani
      # (kama ni create, quantity_was ni 0)
      old_quantity = quantity_before_last_save.to_d
      diff = quantity.to_d - old_quantity
      variant.update!(
        stock_quantity: variant.stock_quantity + diff,
        cost_price: unit_cost.to_d
      )
    end

    purchase.recalculate_total!
  end
end