class TransactionService
  def get_recent_transactions(limit)
    Transaction.order(created_at: :desc).limit(limit).map do |t|
      {
        transactionId: t.id,
        fromWalletId: t.from_wallet_id,
        toWalletId: t.to_wallet_id,
        amount: t.amount.to_f,
        status: t.status,
        idempotencyKey: t.idempotency_key,
        createdAt: t.created_at.iso8601(3)
      }
    end
  end
end
