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
require 'rails_helper'

RSpec.describe Core::Tenant, type: :model do
  subject(:tenant) { build(:core_tenant) }

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name) }
    it { is_expected.to validate_presence_of(:slug) }
    it { is_expected.to validate_uniqueness_of(:slug) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:industry).with_values(restaurant: 0, medical: 1, retail: 2) }
    it { is_expected.to define_enum_for(:status).with_values(active: 0, inactive: 1) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:tenant_users).class_name('Core::TenantUser').dependent(:destroy) }
    it { is_expected.to have_many(:users).through(:tenant_users) }
  end
end
