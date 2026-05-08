# == Schema Information
#
# Table name: core_tenants
#
#  id          :bigint           not null, primary key
#  description :text
#  identifier  :string           not null
#  industry    :integer
#  name        :string           not null
#  phone       :string
#  slug        :string           not null
#  status      :integer          default("active"), not null
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
# Indexes
#
#  index_core_tenants_on_identifier  (identifier) UNIQUE
#  index_core_tenants_on_industry    (industry)
#  index_core_tenants_on_name        (name) UNIQUE
#  index_core_tenants_on_slug        (slug) UNIQUE
#  index_core_tenants_on_status      (status)
#
class Core::Tenant < ApplicationRecord
  enum :industry, { restaurant: 0, medical: 1, retail: 2 }
  enum :status,   { active: 0, inactive: 1 }

  has_many :tenant_users, class_name: "Core::TenantUser", dependent: :destroy
  has_many :users, through: :tenant_users, source: :user

  validates :name, presence: true, uniqueness: true
  validates :slug, presence: true, uniqueness: true
end
