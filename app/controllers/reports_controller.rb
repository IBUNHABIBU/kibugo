# app/controllers/reports_controller.rb
class ReportsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!

  def index
    # Dashboard ya reports — links kwa ripoti zote
  end

  def sales
    @from = params[:from].present? ? Date.parse(params[:from]) : 30.days.ago.to_date
    @to   = params[:to].present? ? Date.parse(params[:to]) : Date.current

    @sales = Sale.completed.where(created_at: @from.beginning_of_day..@to.end_of_day)

    @total_revenue = @sales.sum(:total)
    @total_items   = @sales.joins(:sale_items).sum("sale_items.quantity")
    @total_sales   = @sales.count

    # Mauzo kwa bidhaa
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

    # Gharama ya bidhaa zilizouzwa (COGS) — kwa kutumia cost_price ya sasa
    @total_cogs = @sales.joins(sale_items: :variant)
                        .sum("sale_items.quantity * variants.cost_price")

    @gross_profit = @total_revenue - @total_cogs
    @net_profit = @gross_profit - @total_expenses
  end

  def stock
    @low_stock = Variant.where("stock_quantity <= low_stock_threshold")
                        .includes(:product)
                        .order("stock_quantity ASC")

    @total_stock_value = Variant.sum("stock_quantity * cost_price")
    @total_variants = Variant.count
    @total_products = Product.count
  end

  private

  def require_admin!
    redirect_to root_path, alert: "Not authorized." unless current_user.admin?
  end
end