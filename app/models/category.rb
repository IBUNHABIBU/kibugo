# app/models/category.rb
class Category < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
  validates :slug, presence: true, uniqueness: true

  before_validation :set_slug, on: :create

  scope :ordered, -> { order(:name) }

  private

  def set_slug
    self.slug ||= name.to_s.parameterize
  end
end