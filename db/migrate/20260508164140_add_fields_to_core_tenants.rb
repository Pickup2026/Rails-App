class AddFieldsToCoreTenants < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_column :core_tenants, :phone,    :string
    add_column :core_tenants, :industry, :integer
    add_column :core_tenants, :status,   :integer, default: 0, null: false
    add_index  :core_tenants, :industry, algorithm: :concurrently
    add_index  :core_tenants, :status,   algorithm: :concurrently
  end
end
