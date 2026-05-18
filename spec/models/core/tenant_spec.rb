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
require "rails_helper"

RSpec.describe Core::Tenant, type: :model do
  subject(:tenant) { build(:core_tenant) }

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:slug) }
    it { is_expected.to validate_presence_of(:tier) }
  end

  describe "associations" do
    it { is_expected.to have_many(:tenant_users).class_name("Core::TenantUser").dependent(:destroy) }
    it { is_expected.to have_many(:users).through(:tenant_users) }
    it { is_expected.to have_one(:whatsapp_channel).class_name("Tenant::WhatsappChannel").dependent(:destroy) }
  end

  describe "enums" do
    it "defines tier" do
      expect(described_class.tiers).to eq("starter" => 0, "pro" => 1, "enterprise" => 2)
    end

    it "defaults tier to starter" do
      expect(described_class.new.tier).to eq("starter")
    end

    it "defines industry" do
      expect(described_class.industries).to eq("restaurant" => 0, "medical" => 1, "retail" => 2)
    end

    it "defines status" do
      expect(described_class.statuses).to eq("active" => 0, "inactive" => 1)
    end
  end

  describe "ransack" do
    it "permits name, slug, status, tier, industry for search" do
      expect(described_class.ransackable_attributes).to include("name", "slug", "status", "tier", "industry")
    end
  end
end
