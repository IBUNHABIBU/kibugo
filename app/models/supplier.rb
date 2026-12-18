# app/models/supplier.rb
class Supplier < ApplicationRecord
  has_many :purchases, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true

  scope :search, ->(q) {
    return all if q.blank?
    where("name ILIKE :q OR phone ILIKE :q OR email ILIKE :q", q: "%#{q}%")
  }

  scope :ordered, -> { order(:name) }

  def display_name
    name
  end
end