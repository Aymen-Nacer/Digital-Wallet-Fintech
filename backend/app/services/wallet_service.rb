class WalletService
  def create_wallet(user_id:, initial_balance:)
    user = User.find_by(id: user_id)
    raise ResourceNotFoundException, "User not found with id: #{user_id}" unless user

    if Wallet.exists?(user_id: user_id)
      raise DuplicateResourceException, "Wallet already exists for user id: #{user_id}"
    end

    wallet = Wallet.create!(
      user: user,
      balance: initial_balance,
      created_at: Time.current,
      updated_at: Time.current
    )

    Rails.logger.info("Created wallet id=#{wallet.id} for user id=#{user.id} with balance=#{wallet.balance}")

    wallet_response(wallet, user)
  end

  def get_wallet_by_id(wallet_id)
    wallet = Wallet.includes(:user).find_by(id: wallet_id)
    raise ResourceNotFoundException, "Wallet not found with id: #{wallet_id}" unless wallet

    wallet_response(wallet, wallet.user)
  end

  def deposit(wallet_id, amount)
    wallet = nil

    ActiveRecord::Base.transaction do
      wallet = Wallet.lock("FOR UPDATE").includes(:user).find_by(id: wallet_id)
      raise ResourceNotFoundException, "Wallet not found with id: #{wallet_id}" unless wallet

      wallet.balance += amount
      wallet.updated_at = Time.current
      wallet.save!

      Transaction.create!(
        from_wallet_id: nil,
        to_wallet_id: wallet_id,
        amount: amount,
        status: "DEPOSIT",
        created_at: Time.current
      )
    end

    Rails.logger.info("Deposited #{amount} to wallet id=#{wallet_id}, new balance=#{wallet.balance}")

    wallet_response(wallet, wallet.user)
  end

  def wallet_response(wallet, user)
    {
      id: wallet.id,
      userId: user.id,
      userEmail: user.email,
      balance: wallet.balance.to_f,
      createdAt: wallet.created_at.iso8601(3),
      updatedAt: wallet.updated_at.iso8601(3)
    }
  end
end
