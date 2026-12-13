# app/controllers/sale_items_controller.rb
class SaleItemsController < ApplicationController
  before_action :authenticate_user!

  def destroy
    item = current_user.sales.find(params[:sale_id]).sale_items.find(params[:id])
    sale = item.sale
    item.destroy!

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace("sale_items", partial: "sales/cart", locals: { sale: sale.reload })
      end
      format.html { redirect_to edit_sale_path(sale) }
    end
  end
end