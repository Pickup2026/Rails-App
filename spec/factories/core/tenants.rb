# == Schema Information
#
# Table name: core_tenants
#
#  id               :bigint           not null, primary key
#  description      :text
#  identifier       :string           not null
#  industry         :integer
#  kalendar_enabled :boolean          default(FALSE), not null
#  katalog_enabled  :boolean          default(FALSE), not null
#  name             :string           not null
#  phone            :string
#  slug             :string           not null
#  status           :integer          default("active"), not null
#  tier             :integer          default("starter"), not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_core_tenants_on_identifier  (identifier) UNIQUE
#  index_core_tenants_on_industry    (industry)
#  index_core_tenants_on_name        (name) UNIQUE
#  index_core_tenants_on_slug        (slug) UNIQUE
#  index_core_tenants_on_status      (status)
#  index_core_tenants_on_tier        (tier)
#
FactoryBot.define do
  factory :core_tenant, class: 'Core::Tenant' do
    sequence(:name) { |n| "Tenant #{n}" }
    sequence(:slug) { |n| "tenant-#{n}" }
    sequence(:identifier) { |n| "identifier-#{n}" }
    industry { :restaurant }
    status   { :active }
    tier     { :starter }
    kalendar_enabled { false }
    katalog_enabled  { false }
  end
end
