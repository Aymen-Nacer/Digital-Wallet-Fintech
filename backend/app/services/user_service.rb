class UserService
  def create_user(email:, full_name:)
    if User.exists?(email: email)
      raise DuplicateResourceException, "User with email '#{email}' already exists"
    end

    user = User.create!(
      email: email,
      full_name: full_name,
      created_at: Time.current
    )

    Rails.logger.info("Created user id=#{user.id} email=#{user.email}")

    wallet = Wallet.create!(
      user: user,
      balance: 0,
      created_at: Time.current,
      updated_at: Time.current
    )

    Rails.logger.info("Created wallet id=#{wallet.id} for user id=#{user.id}")

    user_response(user, wallet.id)
  end

  def get_all_users
    User.includes(:wallet).map do |user|
      user_response(user, user.wallet&.id)
    end
  end

  def get_user_by_id(user_id)
    user = User.includes(:wallet).find_by(id: user_id)
    raise ResourceNotFoundException, "User not found with id: #{user_id}" unless user

    user_response(user, user.wallet&.id)
  end

  private

  def user_response(user, wallet_id)
    {
      id: user.id,
      email: user.email,
      fullName: user.full_name,
      walletId: wallet_id,
      createdAt: user.created_at.iso8601(3)
    }
  end
end
