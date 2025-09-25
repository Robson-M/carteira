class CategoriesController < ApplicationController
  before_action :set_category, only: %i[ show edit update destroy ]

  # GET /categories or /categories.json
  def index
    @categories = Category.all
  end

  # GET /categories/1 or /categories/1.json
  def show
    
  end

  # GET /categories/new
  def new
    @category = Category.new
  end

  # GET /categories/1/edit
  def edit
  end

  # POST /categories or /categories.json
  def create
    @asset = @category.assets.new(asset_params)
    if @asset.save
      redirect_to @category.portfolio, notice: "sucesso"
    else
      redirect_to @category.portfolio, alert: "erro"  
    end    
  end

  # PATCH/PUT /categories/1 or /categories/1.json
  def update
    @asset = @category.assets.find(params[:id])
    if @asset.update(asset_params)
      redirect_to @category.portfolio, notice: "ativo atualizado"
    else
      redirect_to @category.portfolio, alert: "erro"
    end
  end

  # DELETE /categories/1 or /categories/1.json
  def destroy
    @category.destroy!

    respond_to do |format|
      format.html { redirect_to categories_path, notice: "Category was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_category
      @category = Category.find(params.expect(:category_id))
    end

    # Only allow a list of trusted parameters through.
    def asset_params
      params.require(:asset).permit(:asset_name, :investment_amount, :monthly_contribution_per_asset)
    end
end
