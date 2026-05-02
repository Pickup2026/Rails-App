class CreateCoreTenants < ActiveRecord::Migration[8.1]
  def change
    create_table :core_tenants do |t|
      t.string :identifier, null: false
      t.string :name, null: false
      t.string :slug, null: false
      t.text :description

      t.timestamps
    end

    add_index :core_tenants, :slug, unique: true
    add_index :core_tenants, :identifier, unique: true
    add_index :core_tenants, :name, unique: true
  end
end
