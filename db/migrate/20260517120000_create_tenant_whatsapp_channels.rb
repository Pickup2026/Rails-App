class CreateTenantWhatsappChannels < ActiveRecord::Migration[8.1]
  def change
    create_table :tenant_whatsapp_channels do |t|
      t.references :tenant, null: false, foreign_key: { to_table: :core_tenants }
      t.string :waba_id, null: false
      t.string :phone_number_id, null: false
      t.string :phone_number, null: false
      t.text :access_token
      t.integer :status, null: false, default: 0
      t.datetime :connected_at
      t.datetime :disconnected_at

      t.timestamps
    end

    add_index :tenant_whatsapp_channels, %i[tenant_id waba_id], unique: true
    add_index :tenant_whatsapp_channels, %i[tenant_id phone_number_id], unique: true
    add_index :tenant_whatsapp_channels, :status
  end
end
