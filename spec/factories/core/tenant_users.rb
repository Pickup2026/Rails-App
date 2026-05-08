# == Schema Information
#
# Table name: core_tenant_users
#
#  id         :bigint           not null, primary key
#  role       :integer          default("member"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  tenant_id  :bigint           not null
#  user_id    :bigint           not null
#
# Indexes
#
#  index_core_tenant_users_on_tenant_id              (tenant_id)
#  index_core_tenant_users_on_tenant_id_and_user_id  (tenant_id,user_id) UNIQUE
#  index_core_tenant_users_on_user_id                (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (tenant_id => core_tenants.id)
#  fk_rails_...  (user_id => core_users.id)
#
FactoryBot.define do
  factory :core_tenant_user, class: 'Core::TenantUser' do
    tenant { association(:core_tenant) }
    user   { association(:core_user) }
    role   { :member }
  end
end
