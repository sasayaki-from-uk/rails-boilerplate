class Invitation < ApplicationRecord
  ROLES = %w[admin member].freeze

  has_secure_token :token

  belongs_to :organization
  belongs_to :invited_by, class_name: "User"

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true, inclusion: { in: ROLES }
  validates :email, uniqueness: { scope: :organization_id, message: "already has a pending invitation for this organization", conditions: -> { where(accepted_at: nil) } }

  validate :user_not_already_member, on: :create

  before_validation :set_expiration, on: :create
  before_validation :normalize_email

  scope :pending, -> { where(accepted_at: nil).where("expires_at > ?", Time.current) }
  scope :expired, -> { where(accepted_at: nil).where("expires_at <= ?", Time.current) }
  scope :accepted, -> { where.not(accepted_at: nil) }

  def pending?
    accepted_at.nil? && !expired?
  end

  def expired?
    expires_at.present? && expires_at <= Time.current
  end

  def accepted?
    accepted_at.present?
  end

  def accept!(user)
    return false if expired? || accepted?
    return false unless user

    transaction do
      organization.memberships.find_or_create_by!(user: user) do |m|
        m.role = role
      end
      update!(accepted_at: Time.current)
    end
  end

  private

  def normalize_email
    self.email = email.strip.downcase if email.present?
  end

  def set_expiration
    self.expires_at ||= 14.days.from_now
  end

  def user_not_already_member
    return unless organization && email.present?

    existing_user = User.find_by(email_address: email.strip.downcase)
    if existing_user && organization.memberships.exists?(user: existing_user)
      errors.add(:email, "is already a member of this organization")
    end
  end
end

