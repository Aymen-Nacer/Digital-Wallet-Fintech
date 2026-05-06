class TransferService
  def transfer(from_wallet_id:, to_wallet_id:, amount:, idempotency_key: nil)
    validate_request(from_wallet_id, to_wallet_id, amount)

    if idempotency_key.present?
      return handle_with_idempotency(from_wallet_id, to_wallet_id, amount, idempotency_key)
    end

    execute_transfer(from_wallet_id, to_wallet_id, amount, nil)
  end

  private

  def validate_request(from_wallet_id, to_wallet_id, amount)
    if from_wallet_id == to_wallet_id
      raise InvalidTransferException, "Cannot transfer to the same wallet"
    end
    if amount <= 0
      raise InvalidTransferException, "Transfer amount must be positive"
    end
  end

  def handle_with_idempotency(from_wallet_id, to_wallet_id, amount, idempotency_key)
    existing = Transaction.find_by(idempotency_key: idempotency_key)

    if existing
      if existing.from_wallet_id != from_wallet_id ||
         existing.to_wallet_id != to_wallet_id ||
         existing.amount != amount
        raise IdempotencyConflictException,
              "Idempotency key '#{idempotency_key}' was already used for a different transfer"
      end

      Rails.logger.info("Idempotency hit for key=#{idempotency_key}, returning existing transaction id=#{existing.id}")
      return transfer_response(existing)
    end

    execute_transfer(from_wallet_id, to_wallet_id, amount, idempotency_key)
  end

  def execute_transfer(from_wallet_id, to_wallet_id, amount, idempotency_key)
    Rails.logger.info("Starting transfer: fromWallet=#{from_wallet_id} toWallet=#{to_wallet_id} amount=#{amount}")

    txn_record = nil

    ActiveRecord::Base.transaction do
      # Lock wallets in consistent order (ascending ID) to prevent deadlocks
      first_lock_id = [from_wallet_id, to_wallet_id].min
      second_lock_id = [from_wallet_id, to_wallet_id].max

      first_locked = Wallet.lock("FOR UPDATE").find_by(id: first_lock_id)
      raise ResourceNotFoundException, "Wallet not found with id: #{first_lock_id}" unless first_locked

      second_locked = Wallet.lock("FOR UPDATE").find_by(id: second_lock_id)
      raise ResourceNotFoundException, "Wallet not found with id: #{second_lock_id}" unless second_locked

      source_wallet = first_lock_id == from_wallet_id ? first_locked : second_locked
      target_wallet = first_lock_id == to_wallet_id ? first_locked : second_locked

      # Validate sufficient balance
      if source_wallet.balance < amount
        Rails.logger.warn(
          "Insufficient balance in wallet id=#{source_wallet.id}: available=#{source_wallet.balance}, requested=#{amount}"
        )

        txn_record = Transaction.create!(
          from_wallet_id: from_wallet_id,
          to_wallet_id: to_wallet_id,
          amount: amount,
          status: "FAILED",
          idempotency_key: idempotency_key,
          failure_reason: "Insufficient balance: available=#{source_wallet.balance}, requested=#{amount}",
          created_at: Time.current
        )

        return transfer_response(txn_record)
      end

      # Debit source
      source_wallet.balance -= amount
      source_wallet.updated_at = Time.current
      source_wallet.save!

      # Credit target
      target_wallet.balance += amount
      target_wallet.updated_at = Time.current
      target_wallet.save!

      txn_record = Transaction.create!(
        from_wallet_id: from_wallet_id,
        to_wallet_id: to_wallet_id,
        amount: amount,
        status: "SUCCESS",
        idempotency_key: idempotency_key,
        failure_reason: nil,
        created_at: Time.current
      )
    end

    Rails.logger.info(
      "Transfer completed: transactionId=#{txn_record.id} fromWallet=#{from_wallet_id} toWallet=#{to_wallet_id} amount=#{amount}"
    )

    transfer_response(txn_record)
  end

  def transfer_response(transaction)
    {
      transactionId: transaction.id,
      fromWalletId: transaction.from_wallet_id,
      toWalletId: transaction.to_wallet_id,
      amount: transaction.amount.to_f,
      status: transaction.status,
      idempotencyKey: transaction.idempotency_key,
      createdAt: transaction.created_at.iso8601(3)
    }
  end
end
