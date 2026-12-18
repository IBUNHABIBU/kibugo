# app/controllers/sales_controller.rb
class SalesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_sale, only: %i[show edit update destroy complete]
  before_action :ensure_draft, only: %i[edit update]

  # app/controllers/sales_controller.rb
def index
  @sales = if current_user.admin?
    Sale.completed
  else
    current_user.sales.completed
  end

  # Filters
  @sales = @sales.where("sales.created_at >= ?", params[:from]) if params[:from].present?
  @sales = @sales.where("sales.created_at <= ?", params[:to]) if params[:to].present?
  @sales = @sales.where(payment_method: params[:payment_method]) if params[:payment_method].present?
  @sales = @sales.where(user_id: params[:user_id]) if params[:user_id].present? && current_user.admin?

  # Summary
  if current_user.admin?
    @today_revenue   = Sale.completed.today.sum(:total)
    @week_revenue    = Sale.completed.where("created_at >= ?", 1.week.ago).sum(:total)
    @month_revenue   = Sale.completed.where("created_at >= ?", 1.month.ago).sum(:total)
  else
    @today_revenue   = current_user.sales.completed.today.sum(:total)
    @week_revenue    = current_user.sales.completed.where("created_at >= ?", 1.week.ago).sum(:total)
    @month_revenue   = current_user.sales.completed.where("created_at >= ?", 1.month.ago).sum(:total)
  end

  @sales = @sales.recent.includes(:user, :sale_items).limit(100)
end

  # app/controllers/sales_controller.rb
# app/controllers/sales_controller.rb
def show
  base = current_user.admin? ? Sale : current_user.sales
  @sale = base.includes(sale_items: { variant: :product }, user: []).find(params[:id])
end

  # Anzisha draft sale mpya na uende kwenye cart
  def new
    sale = current_user.sales.create!(status: "draft", total: 0)
    redirect_to edit_sale_path(sale)
  end

  def edit
    # @sale_item = @sale.sale_items.build
     @sale = current_user.sales.includes(sale_items: { variant: :product }).find(params[:id])
    @variants  = Variant.includes(:product).order("products.name, variants.name")
  end

  # app/controllers/sales_controller.rb
def update
  variant_id = sale_item_params[:variant_id]
  quantity   = sale_item_params[:quantity].to_d
  unit_price = sale_item_params[:unit_price].to_d

  variant = Variant.find(variant_id)

  # Angalia stock
  if variant.stock_quantity < quantity
    return respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "flash",
          partial: "shared/flash_messages",
          locals: { alert: "Stock haitoshi kwa #{variant.display_name}. Iliyopo: #{variant.stock_quantity}" }
        )
      end
      format.html { redirect_to edit_sale_path(@sale), alert: "Stock haitoshi." }
    end
  end

  existing = @sale.sale_items.find_by(variant_id: variant_id)

  if existing
    new_quantity = existing.quantity + quantity
    if variant.stock_quantity < new_quantity
      return respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "flash",
            partial: "shared/flash_messages",
            locals: { alert: "Stock haitoshi. Una #{existing.quantity} kwenye cart, unaongeza #{quantity}. Stock iliyopo: #{variant.stock_quantity}" }
          )
        end
        format.html { redirect_to edit_sale_path(@sale), alert: "Stock haitoshi." }
      end
    end
    existing.update!(quantity: new_quantity, unit_price: unit_price)
    @sale_item = existing
  else
    @sale_item = @sale.sale_items.build(sale_item_params)
    @sale_item.save!
  end

  @sale.recalculate_total!
  @sale.reload

  respond_to do |format|
    format.turbo_stream
    format.html { redirect_to edit_sale_path(@sale) }
  end
end

  # Kamilisha sale
  # app/controllers/sales_controller.rb
def complete
  # 1. Angalia kama cart haina tupu
  if @sale.sale_items.empty?
    return redirect_to edit_sale_path(@sale), alert: "Cart ni tupu. Ongeza bidhaa kwanza."
  end

  # 2. Fanya kazi kwenye transaction (usalamа wa data)
  Sale.transaction do
    @sale.sale_items.includes(:variant).each do |item|
      variant = item.variant
      
      # 3. Angalia kama stock inatosha
      if variant.stock_quantity < item.quantity
        raise "Stock haitoshi kwa #{variant.display_name}. Iliyopo: #{variant.stock_quantity}"
      end
      
      # 4. Punguza stock
      variant.reduce_stock!(item.quantity)
    end

    # 5. Kamilisha sale
    @sale.update!(
      status: "completed",
      payment_method: params[:payment_method] || "cash"
    )
  end

    # 6. Elekeza kwenye risiti
    redirect_to sale_path(@sale), notice: "Mauzo yamekamilika."
  rescue => e
    redirect_to edit_sale_path(@sale), alert: e.message
  end

  # app/controllers/sale_items_controller.rb
def destroy
  item = current_user.sales.find(params[:sale_id]).sale_items.find(params[:id])
  sale = item.sale
  item.destroy!

  respond_to do |format|
    format.turbo_stream do
      render turbo_stream: turbo_stream.replace(
        "sale_items",
        partial: "sales/cart",        # ← hii ni sahihi
        locals: { sale: sale.reload }
      )
    end
    format.html { redirect_to edit_sale_path(sale) }
  end
end

  private

  def set_sale
    @sale = current_user.sales.includes(sale_items: { variant: :product }).find(params[:id])
  end

  def ensure_draft
    redirect_to sale_path(@sale), alert: "Sale hii imekamilika." unless @sale.draft?
  end

  def sale_item_params
    params.require(:sale_item).permit(:variant_id, :quantity, :unit_price)
  end
end