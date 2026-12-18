# app/models/purchase.rb
class Purchase < ApplicationRecord
  belongs_to :user
  belongs_to :supplier
  has_many :purchase_items, dependent: :destroy
  has_many :variants, through: :purchase_items

  accepts_nested_attributes_for :purchase_items, allow_destroy: true

  validates :date, presence: true
  validates :total, numericality: { greater_than_or_equal_to: 0 }
  validate :must_have_items

  before_validation :calculate_total

  scope :recent, -> { order(date: :desc, created_at: :desc) }
  scope :today,  -> { where(date: Date.current) }
  scope :this_month, -> { where(date: Date.current.all_month) }

  def item_count
    purchase_items.count
  end

  def recalculate_total!
    update_column(:total, purchase_items.sum(:line_total))
  end

  private

  def calculate_total
    self.total = purchase_items.sum { |item| item.quantity.to_d * item.unit_cost.to_d }
  end

  def must_have_items
    errors.add(:base, "Purchase must have at least one item") if purchase_items.empty?
  end
end