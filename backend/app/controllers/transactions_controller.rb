class TransactionsController < ApplicationController
  def index
    limit = (params[:limit] || 20).to_i
    transactions = transaction_service.get_recent_transactions(limit)
    render json: transactions
  end

  private

  def transaction_service
    @transaction_service ||= TransactionService.new
  end
end
