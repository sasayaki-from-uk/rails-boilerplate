class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :organizations, through: :memberships
  has_many :sent_invitations, class_name: "Invitation", foreign_key: :invited_by_id, dependent: :destroy
  has_many :received_invitations, class_name: "Invitation", foreign_key: :email, primary_key: :email_address

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  after_create :create_personal_organization

  def personal_organization
    organizations.find_by(personal: true)
  end

  private

  def create_personal_organization
    org_name = email_address.split("@").first.capitalize
    org_name = "Personal" if org_name.blank?

    org = Organization.create!(
      name: "#{org_name}'s Org",
      personal: true
    )
    memberships.create!(organization: org, role: "owner")
  end
end

