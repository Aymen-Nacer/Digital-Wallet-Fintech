class TransfersController < ApplicationController
  def create
    response = transfer_service.transfer(
      from_wallet_id: (params[:fromWalletId] || params[:from_wallet_id]).to_i,
      to_wallet_id: (params[:toWalletId] || params[:to_wallet_id]).to_i,
      amount: (params[:amount]).to_d,
      idempotency_key: params[:idempotencyKey] || params[:idempotency_key]
    )
    render json: response
  end

  private

  def transfer_service
    @transfer_service ||= TransferService.new
  end
end
