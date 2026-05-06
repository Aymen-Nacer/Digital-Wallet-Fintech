class Transaction < ApplicationRecord
  belongs_to :from_wallet, class_name: "Wallet", optional: true
  belongs_to :to_wallet, class_name: "Wallet"

  STATUSES = %w[SUCCESS FAILED DEPOSIT].freeze

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: STATUSES }
  validates :idempotency_key, uniqueness: true, allow_nil: true
end
