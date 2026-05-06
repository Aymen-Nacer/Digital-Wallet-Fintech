class User < ApplicationRecord
  has_one :wallet, dependent: :destroy

  validates :email, presence: { message: "Email is required" },
                    uniqueness: { message: "already exists" },
                    format: { with: URI::MailTo::EMAIL_REGEXP, message: "Email must be valid" }
  validates :full_name, presence: { message: "Full name is required" }
end
