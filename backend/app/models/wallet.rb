class Wallet < ApplicationRecord
  self.locking_column = :version

  belongs_to :user
  has_many :outgoing_transactions, class_name: "Transaction", foreign_key: :from_wallet_id
  has_many :incoming_transactions, class_name: "Transaction", foreign_key: :to_wallet_id

  validates :user_id, uniqueness: true
  validates :balance, presence: true, numericality: { greater_than_or_equal_to: 0 }
end
