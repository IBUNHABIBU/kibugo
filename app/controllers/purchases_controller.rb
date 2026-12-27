# app/controllers/purchases_controller.rb
class PurchasesController < ApplicationController
  include DateFilterHelper
  before_action :authenticate_user!
  before_action :set_purchase, only: %i[show destroy]

  
  def index
    @purchases = Purchase.recent.includes(:user, :supplier)

    @filter = resolve_date_filter(params)
    @from = @filter[:from]
    @to   = @filter[:to]
    @period = @filter[:period]

    @purchases = @purchases.where(date: @from..@to)
    @purchases = @purchases.where(supplier_id: params[:supplier_id]) if params[:supplier_id].present?

    @period_total = @purchases.sum(:total)
    @period_count = @purchases.count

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