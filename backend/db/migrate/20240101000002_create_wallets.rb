class CreateWallets < ActiveRecord::Migration[7.1]
  def change
    create_table :wallets do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.decimal :balance, precision: 19, scale: 4, null: false, default: 0
      t.bigint :version, default: 0
      t.datetime :created_at, null: false
      t.datetime :updated_at, null: false
    end
  end
end
