class CreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      t.string :email, null: false, limit: 255
      t.string :full_name, null: false, limit: 255
      t.datetime :created_at, null: false
    end

    add_index :users, :email, unique: true
  end
end
