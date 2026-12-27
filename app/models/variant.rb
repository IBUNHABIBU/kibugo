# app/models/variant.rb
class Variant < ApplicationRecord
  belongs_to :product
  has_many :sale_items, dependent: :restrict_with_error
  
  has_many :purchase_items, dependent: :restrict_with_error

  UNITS = %w[piece meter roll].freeze

  validates :name, presence: true, uniqueness: { scope: :product_id }
  validates :unit, inclusion: { in: UNITS }
  validates :cost_price, :sell_price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :sku, uniqueness: true, allow_blank: true

  before_validation :normalize_sku

  def display_name
    "#{product.name} — #{name}"
  end

  def low_stock?
    stock_quantity <= low_stock_threshold
  end

  def unit_label(quantity = nil)
    case unit
    when "piece" then "pc"
    when "meter" then "m"
    when "roll"  then "roll"
    end
  end

   def formatted_stock
    qty = unit == "piece" ? stock_quantity.to_i : stock_quantity
    qty = qty.to_i if qty == qty.to_i
    "#{qty} #{unit_label(qty)}"
  end

  def reduce_stock!(amount)
    with_lock do
      new_stock = stock_quantity - amount
      raise "Stock haitoshi kwa #{display_name}. Iliyopo: #{stock_quantity}" if new_stock.negative?
      update!(stock_quantity: new_stock)
    end
  end

 

  private

  def normalize_sku
    self.sku = nil if sku.blank?
  end
end