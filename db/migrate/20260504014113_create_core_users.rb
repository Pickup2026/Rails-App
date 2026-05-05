class CreateCoreUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :core_users do |t|
      t.string :email, null: false
      t.string :first_name
      t.string :last_name
      t.integer :scope, null: false
      t.string :crypted_password
      t.string :salt

      t.timestamps
    end

    add_index :core_users, :email, unique: true
    add_index :core_users, :scope
    add_index :core_users, :first_name
    add_index :core_users, :last_name
  end
end
