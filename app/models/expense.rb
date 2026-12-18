# app/models/expense.rb
class Expense < ApplicationRecord
  belongs_to :user

  CATEGORIES = %w[rent utilities transport supplies maintenance other].freeze

  validates :category, presence: true, inclusion: { in: CATEGORIES }
  validates :amount, numericality: { greater_than: 0 }
  validates :date, presence: true

  scope :today,      -> { where(date: Date.current) }
  scope :recent,     -> { order(date: :desc, created_at: :desc) }
  scope :this_month, -> { where(date: Date.current.all_month) }

  def category_label
    category.humanize
  end
end