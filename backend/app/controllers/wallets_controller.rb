class WalletsController < ApplicationController
  def create
    response = wallet_service.create_wallet(
      user_id: params[:userId] || params[:user_id],
      initial_balance: (params[:initialBalance] || params[:initial_balance] || 0).to_d
    )
    render json: response, status: :created
  end

  def show
    response = wallet_service.get_wallet_by_id(params[:id].to_i)
    render json: response
  end

  def deposit
    amount = params[:amount].to_d
    raise ArgumentError, "Deposit amount must be positive" if amount <= 0

    response = wallet_service.deposit(params[:id].to_i, amount)
    render json: response
  end

  private

  def wallet_service
    @wallet_service ||= WalletService.new
  end
end
