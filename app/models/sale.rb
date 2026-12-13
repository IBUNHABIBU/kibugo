# app/models/sale.rb
class Sale < ApplicationRecord
  belongs_to :user
  has_many :sale_items, dependent: :destroy
  has_many :variants, through: :sale_items

  accepts_nested_attributes_for :sale_items, allow_destroy: true

  validates :total, numericality: { greater_than_or_equal_to: 0 }
  validates :payment_method, inclusion: { in: %w[cash mobile_money card] }, allow_nil: true
  validates :status, inclusion: { in: %w[draft completed] }

  scope :recent,    -> { order(created_at: :desc) }
  scope :today,     -> { where(created_at: Time.zone.now.all_day) }
  scope :completed, -> { where(status: "completed") }
  scope :drafts,    -> { where(status: "draft") }

  def draft?     = status == "draft"
  def completed? = status == "completed"

  def item_count = sale_items.sum(:quantity)

  def recalculate_total!
    update_column(:total, sale_items.sum(:line_total))
  end
end