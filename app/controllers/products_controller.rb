# app/controllers/products_controller.rb
class ProductsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_product, only: %i[show edit update destroy]

 def index
  @products = Product.search(params[:q])
                     .by_category(params[:category_id])
                     .includes(:variants, :category)
                     .order(:name)
end

  def show; end

  def new
    @product = Product.new
    @product.variants.build
  end

  def create
    @product = Product.new(product_params)
    @product.category ||= Category.find_by(name: "Other")
    
    if @product.save
      redirect_to @product, notice: "Bidhaa imeongezwa."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @product.variants.build if @product.variants.empty?
  end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Bidhaa imebadilishwa."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @product.destroy
    redirect_to products_path, notice: "Bidhaa imefutwa."
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  
    def product_params
      params.require(:product).permit(
        :name, :brand, :category_id, :description,
        variants_attributes: %i[id name sku unit cost_price sell_price
                                stock_quantity low_stock_threshold _destroy]
      )
    end
end