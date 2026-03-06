class PortfolioController < ApplicationController
  before_action :set_portfolio, only: %i[ show edit update destroy ]
  
  def index
    @portfolios = Portfolio.all
    @assets = Asset.all
  end
 
  def show
    @portfolio = Portfolio.find(params[:id])
    @category = Category.find(params[:id])
    @portfolios = Portfolio.all
    @categories = Category.all
    @assets = Asset.all

    # @categories = @portfolio.categories.includes(:assets).order(:category_name)           ordem

    # @categories.each { |category| category.assets.build }
  end

  def new
      @portfolio = Portfolio.new
      @categories = Category.new
      @portfolio.categories = Category.find(params[:categories_id])
  end

  def edit
    @portfolio = Portfolio.find(params[:id])
    @category = Category.find(params[:id])
    @portfolios = Portfolio.all
    @categories = Category.all
    # category.assets.build

  end

  def create
    @portfolio = Portfolio.new(portfolio_params)
    
    respond_to do|format|
    if @portfolio.save
      format.html { redirect_to @portfolio, notice: "Active was successfully created." }
      format.json { render :show, status: :created, location: @portfolio }
      else
      format.html { render :new, status: :unprocessable_entity }
      format.json { render json: @portfolio.errors, status: :unprocessable_entity }
      end
    end
  end

  
  def update
    respond_to do |format|
      if @portfolio.update(portfolio_params)
        format.html { redirect_to @portfolio, notice: "Active was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @portfolio }
        format.turbo_stream
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @portfolio.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @portfolio.destroy

    respond_to do |format|
      format.html { redirect_to portfolio_path, notice: "Active was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end


  private

  def set_portfolio
    @portfolio = Portfolio.find(params[:id])
  end

  def portfolio_params
    params.require(:portfolio).permit(:total_investment_value, :monthly_total_contribution, :name_portfolio, :description_portfolio, categories_attributes:[:id, :category_name, :category_percentage, :allocated, :monthly_contribution, :_destroy, assets_attributes:[:id, :asset_name, :investment_amount, :monthly_contribution_per_asset, :percentage_asset, :amount_asset, :target_value, :_destroy]])
    end
  end