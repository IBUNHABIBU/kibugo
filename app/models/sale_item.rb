# app/models/sale_item.rb
class SaleItem < ApplicationRecord
  belongs_to :sale
  belongs_to :variant

  validates :quantity, numericality: { greater_than: 0 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }

  before_validation :set_line_total
  after_commit :recalculate_sale_total, on: %i[create update destroy]

  private

  def set_line_total
    self.line_total = quantity.to_d * unit_price.to_d if quantity && unit_price
  end

  def recalculate_sale_total
    sale.recalculate_total!
  end
end