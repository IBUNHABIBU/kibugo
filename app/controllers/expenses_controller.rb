# app/controllers/expenses_controller.rb
class ExpensesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!
  before_action :set_expense, only: %i[edit update destroy]

  def index
    @expenses = Expense.recent.includes(:user)

    # Filters
    @expenses = @expenses.where(category: params[:category]) if params[:category].present?
    @expenses = @expenses.where("date >= ?", params[:from]) if params[:from].present?
    @expenses = @expenses.where("date <= ?", params[:to]) if params[:to].present?

    # Summary
    @today_total = Expense.today.sum(:amount)
    @month_total = Expense.this_month.sum(:amount)
    @total_count = @expenses.count

    @expenses = @expenses.limit(100)
  end

  def new
    @expense = current_user.expenses.build(date: Date.current)
  end

  def create
    @expense = current_user.expenses.build(expense_params)
    if @expense.save
      redirect_to expenses_path, notice: "Matumizi yameongezwa."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @expense.update(expense_params)
      redirect_to expenses_path, notice: "Matumizi yamebadilishwa."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @expense.destroy
    redirect_to expenses_path, notice: "Matumizi yamefutwa."
  end

  private

  def set_expense
    @expense = Expense.find(params[:id])
  end

  def require_admin!
    redirect_to root_path, alert: "Not authorized." unless current_user.admin?
  end

  def expense_params
    params.require(:expense).permit(:category, :amount, :date, :notes)
  end
end