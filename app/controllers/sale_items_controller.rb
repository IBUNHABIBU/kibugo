# app/controllers/sale_items_controller.rb
class SaleItemsController < ApplicationController
  before_action :authenticate_user!

 def update
  item = current_user.sales.find(params[:sale_id]).sale_items.find(params[:id])
  sale = item.sale

  new_quantity = params[:sale_item][:quantity].to_d

  # Angalia stock
  if new_quantity > item.variant.stock_quantity
    return respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "flash",
          partial: "shared/flash_messages",
          locals: { alert: "Stock haitoshi. Iliyopo: #{item.variant.stock_quantity}" }
        )
      end
      format.html { redirect_to edit_sale_path(sale), alert: "Stock haitoshi." }
    end
  end

  if new_quantity <= 0
    item.destroy!
  else
    item.update!(quantity: new_quantity)
  end

  sale.recalculate_total!
  sale.reload

  respond_to do |format|
    format.turbo_stream do
      render turbo_stream: turbo_stream.replace(
        "sale_items",
        partial: "sales/cart",
        locals: { sale: sale }
      )
    end
    format.html { redirect_to edit_sale_path(sale) }
  end
end

  def destroy
    item = current_user.sales.find(params[:sale_id]).sale_items.find(params[:id])
    sale = item.sale
    item.destroy!
    sale.recalculate_total!
    sale.reload

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "sale_items",
          partial: "sales/cart",
          locals: { sale: sale }
        )
      end
      format.html { redirect_to edit_sale_path(sale) }
    end
  end
end