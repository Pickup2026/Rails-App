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
require 'rails_helper'

RSpec.describe Core::TenantUser, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:tenant).class_name('Core::Tenant') }
    it { is_expected.to belong_to(:user).class_name('Core::User') }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:role).with_values(owner: 0, member: 1) }
  end

  describe 'validations' do
    subject { create(:core_tenant_user) }

    it { is_expected.to validate_uniqueness_of(:user_id).scoped_to(:tenant_id) }
  end

  describe 'acts_as_tenant isolation' do
    let!(:tenant_a) { create(:core_tenant) }
    let!(:tenant_b) { create(:core_tenant) }
    let!(:user_a)   { create(:core_user) }
    let!(:user_b)   { create(:core_user) }

    before do
      create(:core_tenant_user, tenant: tenant_a, user: user_a)
      create(:core_tenant_user, tenant: tenant_b, user: user_b)
    end

    it 'scopes records to the current tenant' do
      ActsAsTenant.with_tenant(tenant_a) do
        expect(Core::TenantUser.count).to eq(1)
        expect(Core::TenantUser.pluck(:tenant_id)).to eq([ tenant_a.id ])
      end
    end

    it 'does not expose records from other tenants' do
      ActsAsTenant.with_tenant(tenant_b) do
        expect(Core::TenantUser.count).to eq(1)
        expect(Core::TenantUser.pluck(:tenant_id)).to eq([ tenant_b.id ])
      end
    end
  end
end
