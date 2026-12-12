class Membership < ApplicationRecord
  ROLES = %w[owner admin member].freeze

  belongs_to :user
  belongs_to :organization

  validates :role, presence: true, inclusion: { in: ROLES }
  validates :user_id, uniqueness: { scope: :organization_id, message: "is already a member of this organization" }

  validate :ensure_at_least_one_owner, on: :update
  before_destroy :ensure_not_last_owner

  scope :owners, -> { where(role: "owner") }
  scope :admins, -> { where(role: %w[owner admin]) }
  scope :regular_members, -> { where(role: "member") }

  def owner?
    role == "owner"
  end

  def admin?
    role == "owner" || role == "admin"
  end

  def member?
    role == "member"
  end

  private

  def ensure_at_least_one_owner
    if role_was == "owner" && role != "owner"
      if organization.memberships.where(role: "owner").where.not(id: id).none?
        errors.add(:role, "cannot be changed because an organization must have at least one owner")
      end
    end
  end

  def ensure_not_last_owner
    if owner? && organization.memberships.where(role: "owner").count <= 1
      errors.add(:base, "Cannot remove the last owner of the organization")
      throw :abort
    end
  end
end

