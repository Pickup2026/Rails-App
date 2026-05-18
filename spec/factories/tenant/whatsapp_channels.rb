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
FactoryBot.define do
  factory :tenant_whatsapp_channel, class: "Tenant::WhatsappChannel" do
    association :tenant, factory: :core_tenant
    sequence(:waba_id) { |n| "WABA-#{n}" }
    sequence(:phone_number_id) { |n| "PN-#{n}" }
    sequence(:phone_number) { |n| "+59399999#{format('%04d', n)}" }
    access_token { "EAAGm0PX4ZBPtest-token" }
    status { :pending }

    trait :connected do
      status { :connected }
      connected_at { Time.current }
    end

    trait :disconnected do
      status { :disconnected }
      access_token { nil }
      disconnected_at { Time.current }
    end
  end
end
