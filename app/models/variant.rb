# app/models/variant.rb
class Variant < ApplicationRecord
  belongs_to :product

  UNITS = %w[piece meter roll].freeze

  validates :name, presence: true, uniqueness: { scope: :product_id }
  validates :unit, inclusion: { in: UNITS }
  validates :cost_price, :sell_price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :sku, uniqueness: true, allow_blank: true

  def display_name
    "#{product.name} — #{name}"
  end

  def low_stock?
    stock_quantity <= low_stock_threshold
  end

  def unit_label
    case unit
    when "piece" then "pcs"
    when "meter" then "m"
    when "roll"  then "rolls"
    end
  end

  def formatted_stock
    if unit == "piece"
      "#{stock_quantity.to_i} #{unit_label}"
    else
      "#{stock_quantity} #{unit_label}"
    end
  end
end