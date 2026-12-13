# app/controllers/sales_controller.rb
class SalesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_sale, only: %i[show edit update destroy complete]
  before_action :ensure_draft, only: %i[edit update]

  def index
    @sales = Sale.completed.recent.includes(:user, :sale_items).limit(100)
  end

  def show; end

  # Anzisha draft sale mpya na uende kwenye cart
  def new
    sale = current_user.sales.create!(status: "draft", total: 0)
    redirect_to edit_sale_path(sale)
  end

  def edit
    # @sale_item = @sale.sale_items.build
    @variants  = Variant.includes(:product).order("products.name, variants.name")
  end

  # Anaongeza SaleItem kwenye draft
  def update
    @sale_item = @sale.sale_items.build(sale_item_params)

    respond_to do |format|
      if @sale_item.save
        format.turbo_stream
        format.html { redirect_to edit_sale_path(@sale) }
      else
        format.turbo_stream { render turbo_stream: turbo_stream.replace("flash", partial: "shared/flash_messages", locals: { alert: @sale_item.errors.full_messages.to_sentence }) }
        format.html { redirect_to edit_sale_path(@sale), alert: @sale_item.errors.full_messages.to_sentence }
      end
    end
  end

  # Kamilisha sale
  def complete
    Sale.transaction do
      @sale.sale_items.each { |item| item.variant.reduce_stock!(item.quantity) }
      @sale.update!(status: "completed", payment_method: params[:payment_method] || "cash")
    end
    redirect_to sale_path(@sale), notice: "Mauzo yamekamilika."
  rescue => e
    redirect_to edit_sale_path(@sale), alert: e.message
  end

  def destroy
    @sale.destroy
    redirect_to sales_path, notice: "Draft imefutwa."
  end

  private

  def set_sale
    @sale = current_user.sales.find(params[:id])
  end

  def ensure_draft
    redirect_to sale_path(@sale), alert: "Sale hii imekamilika." unless @sale.draft?
  end

  def sale_item_params
    params.require(:sale_item).permit(:variant_id, :quantity, :unit_price)
  end
end