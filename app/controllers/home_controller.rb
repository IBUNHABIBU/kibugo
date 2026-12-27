# app/controllers/home_controller.rb
class HomeController < ApplicationController
  include DateFilterHelper

  before_action :authenticate_user!

  def index
    @is_new_store = Category.count == 0

    if @is_new_store
      @categories_count = Category.count
      @products_count   = Product.count
      @sales_count      = Sale.completed.count
    else
      @period = params[:period] || "today"
      @filter = resolve_period(@period, params[:month], params[:year])
      @from = @filter[:from]
      @to   = @filter[:to]

      base = current_user.admin? ? Sale : current_user.sales
      sales = base.completed.where(created_at: @from.beginning_of_day..@to.end_of_day)

      @sales_total    = sales.sum(:total)
      @cogs_total     = sales.joins(sale_items: :variant).sum("sale_items.quantity * variants.cost_price")
      @gross_profit   = @sales_total - @cogs_total
      @expenses_total = current_user.admin? ? Expense.where(date: @from..@to).sum(:amount) : 0
      @net_profit     = @gross_profit - @expenses_total

      @chart_data = build_chart_data(sales, @filter)

      @low_stock_variants = Variant.where("stock_quantity <= low_stock_threshold")
                                    .includes(:product)
                                    .limit(10)
      @recent_sales = sales.recent.limit(5)
    end
  end

  private

  def resolve_period(period, month = nil, year = nil)
    year = (year.presence || Date.current.year).to_i

    case period
    when "today"
      { from: Date.current, to: Date.current }
    when "week"
      { from: Date.current.beginning_of_week, to: Date.current.end_of_week }
    when "month"
      { from: Date.current.beginning_of_month, to: Date.current.end_of_month }
    when "q1"
      { from: Date.new(year, 1, 1), to: Date.new(year, 3, 31) }
    when "q2"
      { from: Date.new(year, 4, 1), to: Date.new(year, 6, 30) }
    when "q3"
      { from: Date.new(year, 7, 1), to: Date.new(year, 9, 30) }
    when "q4"
      { from: Date.new(year, 10, 1), to: Date.new(year, 12, 31) }
    when "specific_month"
      month = (month.presence || Date.current.month).to_i
      { from: Date.new(year, month, 1), to: Date.new(year, month, -1) }
    when "year"
      { from: Date.new(year, 1, 1), to: Date.new(year, 12, 31) }
    else
      { from: Date.current, to: Date.current }
    end
  end

  # app/controllers/home_controller.rb — build_chart_data
# app/controllers/home_controller.rb
def build_chart_data(sales, filter)
  days = (filter[:from]..filter[:to]).to_a

  if days.size <= 31
    sales_by_day = sales.group("DATE(sales.created_at)::date").sum(:total)
    expenses_by_day = current_user.admin? ? Expense.where(date: filter[:from]..filter[:to]).group(:date).sum(:amount) : {}

    {
      labels: days.map { |d| d.strftime("%d/%m") },
      sales:  days.map { |d| sales_by_day[d] || 0 },
      expenses: days.map { |d| expenses_by_day[d] || 0 }
    }
  else
    sales_by_month = sales.group("DATE_TRUNC('month', sales.created_at)::date").sum(:total)
    expenses_by_month = current_user.admin? ? Expense.where(date: filter[:from]..filter[:to]).group("DATE_TRUNC('month', date)::date").sum(:amount) : {}

    months = (filter[:from].beginning_of_month..filter[:to].beginning_of_month).to_a
    {
      labels: months.map { |m| m.strftime("%b %Y") },
      sales:  months.map { |m| sales_by_month[m] || 0 },
      expenses: months.map { |m| expenses_by_month[m] || 0 }
    }
  end
end

end