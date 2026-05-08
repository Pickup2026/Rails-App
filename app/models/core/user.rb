# == Schema Information
#
# Table name: core_users
#
#  id               :bigint           not null, primary key
#  crypted_password :string
#  email            :string           not null
#  first_name       :string
#  last_name        :string
#  salt             :string
#  scope            :integer          not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_core_users_on_email       (email) UNIQUE
#  index_core_users_on_first_name  (first_name)
#  index_core_users_on_last_name   (last_name)
#  index_core_users_on_scope       (scope)
#
class Core::User < ApplicationRecord
  authenticates_with_sorcery!

  enum :scope, { admin: 0, customer: 1 }

  has_many :tenant_users, class_name: "Core::TenantUser", dependent: :destroy
  has_many :tenants, through: :tenant_users, source: :tenant

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: { case_sensitive: false }
  validates :password, presence: true, on: :create
  validates :password, length: { minimum: 8 }, if: -> { new_record? || password.present? }

  def primary_tenant
    tenants.first
  end
end
