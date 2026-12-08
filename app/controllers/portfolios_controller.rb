class PortfoliosController < ApplicationController
  before_action :set_portfolio, only: %i[show update destroy]

  def index
    @portfolios = Portfolio.includes(categories: :assets).order(:name)
    @portfolio = Portfolio.new
  end

  def show
  end

  def create
    @portfolio = Portfolio.new(portfolio_params)

    if @portfolio.save
      redirect_to @portfolio, notice: "Carteira criada. Agora adicione categorias e ativos."
    else
      @portfolios = Portfolio.includes(categories: :assets).order(:name)
      render :index, status: :unprocessable_content
    end
  end

  def update
    if @portfolio.update(portfolio_params)
      redirect_to @portfolio, notice: "Alterações salvas."
    else
      render :show, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotUnique
    @portfolio.errors.add(:base, "Existem nomes repetidos de categorias ou ativos.")
    render :show, status: :unprocessable_content
  end

  def destroy
    @portfolio.destroy!
    redirect_to portfolios_path, notice: "Carteira \"#{@portfolio.name}\" excluída.", status: :see_other
  end

  private

  def set_portfolio
    @portfolio = Portfolio.includes(categories: :assets).find(params.expect(:id))
  end

  def portfolio_params
    params.expect(portfolio: [
      :name, :description, :total_value, :monthly_contribution,
      categories_attributes: [ [
        :id, :position, :name, :target_percentage, :allocated_value, :monthly_contribution, :_destroy,
        assets_attributes: [ [
          :id, :position, :name, :invested_amount, :balance, :monthly_contribution, :target_price, :quantity, :target_percentage, :_destroy
        ] ]
      ] ]
    ])
  end
end
