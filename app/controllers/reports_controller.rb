# app/controllers/reports_controller.rb
class ReportsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!

  def index
    # Dashboard ya reports — links kwa ripoti zote
  end

 # app/controllers/reports_controller.rb
def sales
  @from = params[:from].present? ? Date.parse(params[:from]) : 30.days.ago.to_date
  @to   = params[:to].present? ? Date.parse(params[:to]) : Date.current

  @sales = Sale.completed.where(created_at: @from.beginning_of_day..@to.end_of_day)

  @total_revenue = @sales.sum(:total)
  @total_items   = @sales.joins(:sale_items).sum("sale_items.quantity")
  @total_sales   = @sales.count

  # Mauzo kwa siku (line chart)
  @sales_by_day = @sales.group("DATE(created_at)").sum(:total)
                        .transform_keys { |d| d.strftime("%d/%m") }

  # Mauzo kwa category (pie chart)
  @sales_by_category = @sales.joins(sale_items: { variant: :product })
                             .joins("INNER JOIN categories ON categories.id = products.category_id")
                             .group("categories.name")
                             .sum("sale_items.line_total")

  # Mauzo kwa bidhaa (bar chart — top 10)
  @sales_by_product = @sales.joins(sale_items: { variant: :product })
                            .group("products.name", "variants.name")
                            .select("products.name AS product_name, variants.name AS variant_name, SUM(sale_items.quantity) AS total_quantity, SUM(sale_items.line_total) AS total_revenue")
                            .order("total_revenue DESC")
                            .limit(10)

  # Mauzo kwa mtumiaji
  @sales_by_user = @sales.joins(:user)
                         .group("users.first_name", "users.last_name")
                         .select("users.first_name, users.last_name, COUNT(sales.id) AS total_sales, SUM(sales.total) AS total_revenue")
                         .order("total_revenue DESC")
end

  def profit
  @from = params[:from].present? ? Date.parse(params[:from]) : 30.days.ago.to_date
  @to   = params[:to].present? ? Date.parse(params[:to]) : Date.current

  @sales = Sale.completed.where(created_at: @from.beginning_of_day..@to.end_of_day)
  @expenses = Expense.where(date: @from..@to)

  @total_revenue = @sales.sum(:total)
  @total_expenses = @expenses.sum(:amount)
  @total_cogs = @sales.joins(sale_items: :variant).sum("sale_items.quantity * variants.cost_price")
  @gross_profit = @total_revenue - @total_cogs
  @net_profit = @gross_profit - @total_expenses

  # Faida kwa siku (line chart — revenue vs expenses)
  @profit_by_day = {}
  (@from..@to).each do |date|
    day_sales = Sale.completed.where(created_at: date.all_day).sum(:total)
    day_expenses = Expense.where(date: date).sum(:amount)
    @profit_by_day[date.strftime("%d/%m")] = day_sales - day_expenses
  end
end

  def stock
  @low_stock = Variant.where("stock_quantity <= low_stock_threshold")
                      .includes(:product)
                      .order("stock_quantity ASC")
  @total_stock_value = Variant.sum("stock_quantity * cost_price")
  @total_variants = Variant.count
  @total_products = Product.count

  # Stock kwa category (bar chart)
  @stock_by_category = Variant.joins(product: :category)
                              .group("categories.name")
                              .sum("variants.stock_quantity * variants.cost_price")
end

  private

  def require_admin!
    redirect_to root_path, alert: "Not authorized." unless current_user.admin?
  end
end