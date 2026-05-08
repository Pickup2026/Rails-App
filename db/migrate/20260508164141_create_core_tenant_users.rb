class CreateCoreTenantUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :core_tenant_users do |t|
      t.references :tenant, null: false, foreign_key: { to_table: :core_tenants }, index: true
      t.references :user,   null: false, foreign_key: { to_table: :core_users },   index: true
      t.integer    :role,   null: false, default: 1
      t.timestamps
    end

    add_index :core_tenant_users, [ :tenant_id, :user_id ], unique: true
  end
end
