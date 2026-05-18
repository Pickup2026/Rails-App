# == Schema Information
#
# Table name: tenant_whatsapp_channels
#
#  id              :bigint           not null, primary key
#  access_token    :text
#  connected_at    :datetime
#  disconnected_at :datetime
#  phone_number    :string           not null
#  status          :integer          default("pending"), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  phone_number_id :string           not null
#  tenant_id       :bigint           not null
#  waba_id         :string           not null
#
# Indexes
#
#  idx_on_tenant_id_phone_number_id_9ecb9db572              (tenant_id,phone_number_id) UNIQUE
#  index_tenant_whatsapp_channels_on_status                 (status)
#  index_tenant_whatsapp_channels_on_tenant_id              (tenant_id)
#  index_tenant_whatsapp_channels_on_tenant_id_and_waba_id  (tenant_id,waba_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (tenant_id => core_tenants.id)
#
class Tenant::WhatsappChannel < ApplicationRecord
  acts_as_tenant :tenant, class_name: "Core::Tenant"

  encrypts :access_token

  enum :status, { pending: 0, connected: 1, disconnected: 2 }, default: :pending

  validates :waba_id, :phone_number_id, :phone_number, presence: true
  validates :waba_id, uniqueness: { scope: :tenant_id }
  validates :phone_number_id, uniqueness: { scope: :tenant_id }
end
