class PortfolioController < ApplicationController
  before_action :set_portfolio, only: %i[ show edit update destroy ]
  
  def index
    @portfolios = Portfolio.all
  end

  def show
  end

  def new
    @portfolio = Portfolio.new
  end

  def edit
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
    @portfolio = Portfolio.find(params.expect(:id))
  end

  def portfolio_params
    params.expect(portfolio: [ :total_investment_value, :monthly_contribution])
    end
  end