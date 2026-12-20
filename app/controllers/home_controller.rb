# app/controllers/home_controller.rb
class HomeController < ApplicationController
  before_action :authenticate_user!

  def index
    @is_new_store = Category.count == 0

    if @is_new_store
      @categories_count = Category.count
      @products_count   = Product.count
      @sales_count      = Sale.completed.count
    else
      @today_sales    = current_user.admin? ? Sale.completed.today : current_user.sales.completed.today
      @today_revenue  = @today_sales.sum(:total)
      @today_items    = @today_sales.joins(:sale_items).sum("sale_items.quantity")
      @today_expenses = current_user.admin? ? Expense.today.sum(:amount) : 0
      @low_stock_variants = Variant.where("stock_quantity <= low_stock_threshold")
                                    .includes(:product)
                                    .limit(10)
      @recent_sales = @today_sales.recent.limit(5)
    end
    # Dashboard
if current_user.admin?
  @sales_by_day = Sale.completed.where(created_at: 7.days.ago..Time.current)
                                .group("DATE(created_at)")
                                .sum(:total)
                                .transform_keys { |d| d.strftime("%d/%m") }
else
  @sales_by_day = current_user.sales.completed.where(created_at: 7.days.ago..Time.current)
                                .group("DATE(created_at)")
                                .sum(:total)
                                .transform_keys { |d| d.strftime("%d/%m") }
end
  end
end