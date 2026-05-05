# == Schema Information
#
# Table name: core_tenants
#
#  id          :bigint           not null, primary key
#  description :text
#  identifier  :string           not null
#  name        :string           not null
#  slug        :string           not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
# Indexes
#
#  index_core_tenants_on_identifier  (identifier) UNIQUE
#  index_core_tenants_on_name        (name) UNIQUE
#  index_core_tenants_on_slug        (slug) UNIQUE
#
FactoryBot.define do
  factory :core_tenant, class: 'Core::Tenant' do
  end
end
