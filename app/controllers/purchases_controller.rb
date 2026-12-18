# app/controllers/purchases_controller.rb
class PurchasesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_purchase, only: %i[show destroy]

  def index
    @purchases = Purchase.recent.includes(:user, :supplier)

    # Filters
    @purchases = @purchases.where(supplier_id: params[:supplier_id]) if params[:supplier_id].present?
    @purchases = @purchases.where("date >= ?", params[:from]) if params[:from].present?
    @purchases = @purchases.where("date <= ?", params[:to]) if params[:to].present?

    # Summary
    @today_total = Purchase.today.sum(:total)
    @month_total = Purchase.this_month.sum(:total)

    @purchases = @purchases.limit(100)
  end

  def show; end

  def new
    @purchase = current_user.purchases.build(date: Date.current)
    @purchase.purchase_items.build
    @suppliers = Supplier.ordered
    @variants = Variant.includes(:product).order("products.name, variants.name")
  end

  def create
    @purchase = current_user.purchases.build(purchase_params)

    if @purchase.save
      redirect_to purchase_path(@purchase), notice: "Ununuzi umeongezwa."
    else
      @suppliers = Supplier.ordered
      @variants = Variant.includes(:product).order("products.name, variants.name")
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @purchase.destroy
    redirect_to purchases_path, notice: "Ununuzi umefutwa."
  end

  private

  def set_purchase
    @purchase = Purchase.includes(:user, :supplier, purchase_items: { variant: :product }).find(params[:id])
  end

  def purchase_params
    params.require(:purchase).permit(
      :supplier_id, :date, :notes,
      purchase_items_attributes: %i[id variant_id quantity unit_cost _destroy]
    )
  end
end