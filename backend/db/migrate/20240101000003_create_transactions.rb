class CreateTransactions < ActiveRecord::Migration[7.1]
  def change
    create_table :transactions do |t|
      t.references :from_wallet, null: true, foreign_key: { to_table: :wallets }
      t.references :to_wallet, null: false, foreign_key: { to_table: :wallets }
      t.decimal :amount, precision: 19, scale: 4, null: false
      t.string :status, limit: 10, null: false
      t.string :idempotency_key, limit: 64
      t.string :failure_reason, limit: 500
      t.datetime :created_at, null: false
    end

    add_index :transactions, :idempotency_key, unique: true
  end
end
