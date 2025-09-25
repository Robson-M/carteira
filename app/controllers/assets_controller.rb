# app/controllers/assets_controller.rb
class AssetsController < ApplicationController
  before_action :set_portfolio
  before_action :set_category
  before_action :set_asset, only: [:edit, :update, :destroy]

  def edit
    # @asset já está definido por set_asset
  end

  def update
    if @asset.update(asset_params)
      redirect_to @portfolio, notice: 'Ativo atualizado com sucesso!'
    else
      render :edit
    end
  end

  private

  def set_portfolio
    @portfolio = Portfolio.find(params[:portfolio_id])
  end

  def set_category
    @category = @portfolio.categories.find(params[:category_id])
  end

  def set_asset
    @asset = @category.assets.find(params[:id])
  end

  def asset_params
    params.require(:asset).permit(:asset_name, :investment_amount, :monthly_contribution_per_asset)
  end
end