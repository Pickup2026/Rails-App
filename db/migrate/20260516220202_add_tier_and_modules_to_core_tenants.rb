class AddTierAndModulesToCoreTenants < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_column :core_tenants, :tier,             :integer, null: false, default: 0
    add_column :core_tenants, :kalendar_enabled, :boolean, null: false, default: false
    add_column :core_tenants, :katalog_enabled,  :boolean, null: false, default: false

    add_index :core_tenants, :tier, algorithm: :concurrently
  end
end
