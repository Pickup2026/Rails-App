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
require "rails_helper"

RSpec.describe Tenant::WhatsappChannel, type: :model do
  subject(:model) { build(:tenant_whatsapp_channel) }

  describe "associations" do
    it { is_expected.to belong_to(:tenant).class_name("Core::Tenant") }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:waba_id) }
    it { is_expected.to validate_presence_of(:phone_number_id) }
    it { is_expected.to validate_presence_of(:phone_number) }

    it "validates uniqueness of waba_id scoped to tenant_id" do
      tenant = create(:core_tenant)
      create(:tenant_whatsapp_channel, tenant: tenant, waba_id: "WABA-1", phone_number_id: "PN-1")

      duplicate = build(:tenant_whatsapp_channel, tenant: tenant, waba_id: "WABA-1", phone_number_id: "PN-2")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:waba_id]).to include("has already been taken")
    end

    it "validates uniqueness of phone_number_id scoped to tenant_id" do
      tenant = create(:core_tenant)
      create(:tenant_whatsapp_channel, tenant: tenant, phone_number_id: "PN-1", waba_id: "WABA-1")

      duplicate = build(:tenant_whatsapp_channel, tenant: tenant, phone_number_id: "PN-1", waba_id: "WABA-2")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:phone_number_id]).to include("has already been taken")
    end
  end

  describe "enum status" do
    it "defines pending/connected/disconnected" do
      expect(described_class.statuses).to eq("pending" => 0, "connected" => 1, "disconnected" => 2)
    end

    it "defaults to pending" do
      expect(build(:tenant_whatsapp_channel).status).to eq("pending")
    end
  end

  describe "encryption of access_token" do
    it "stores access_token encrypted" do
      tenant = create(:core_tenant)
      channel = create(:tenant_whatsapp_channel, tenant: tenant, access_token: "EAAGm0PX4ZBPlaintext")

      raw = described_class.connection.select_value(
        "SELECT access_token FROM tenant_whatsapp_channels WHERE id = #{channel.id}"
      )

      expect(raw).not_to include("EAAGm0PX4ZBPlaintext")
      expect(channel.reload.access_token).to eq("EAAGm0PX4ZBPlaintext")
    end
  end
end
