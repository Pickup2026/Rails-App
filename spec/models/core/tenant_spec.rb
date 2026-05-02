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
require 'rails_helper'

RSpec.describe Core::Tenant, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
