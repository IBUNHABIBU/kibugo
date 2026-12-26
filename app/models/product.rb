# app/models/product.rb
class Product < ApplicationRecord
  belongs_to :category
  has_many :variants, dependent: :destroy

  validates :name, presence: true
  
  accepts_nested_attributes_for :variants, allow_destroy: true 

  scope :search, ->(q) {
    return all if q.blank?
    where("products.name ILIKE :q OR products.brand ILIKE :q", q: "%#{q}%")
  }

  scope :by_category, ->(id) { where(category_id: id) if id.present? }
  def low_stock?
    variants.any?(&:low_stock?)
  end

   def total_stock
    variants.sum(&:stock_quantity)
  end
end