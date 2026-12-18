class Expense < ApplicationRecord
  belongs_to :user, optional: true

  CATEGORIES = %w[bango spares electricity rent transport tools food salaries internet maintenance other shipping].freeze

  validates :category, :description, :amount, :spent_on, presence: true
  validates :category, inclusion: { in: CATEGORIES }
  validates :amount, numericality: { greater_than_or_equal_to: 0 }

  scope :today, -> { where(date: Date.current) }
  scope :recent, -> { order(date: :desc, created_at: :desc) }
  scope :this_month, -> { where(date: Date.current.all_month) }
end
