class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :invitations, dependent: :destroy
  has_many :posts, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: { case_sensitive: false }, format: { with: /\A[a-z0-9\-]+\z/, message: "only allows lowercase letters, numbers, and hyphens" }

  before_validation :generate_slug, on: :create

  def owner_membership
    memberships.find_by(role: "owner")
  end

  def owner
    owner_membership&.user
  end

  def role_for(user)
    return nil unless user
    memberships.find_by(user: user)&.role
  end

  def owner?(user)
    role_for(user) == "owner"
  end

  def admin?(user)
    role = role_for(user)
    role == "owner" || role == "admin"
  end

  def member?(user)
    memberships.exists?(user: user)
  end

  private

  def generate_slug
    return if slug.present?
    return if name.blank?

    base_slug = name.parameterize
    base_slug = "org" if base_slug.blank?
    candidate = base_slug
    counter = 1

    while Organization.exists?(slug: candidate)
      candidate = "#{base_slug}-#{counter}"
      counter += 1
    end

    self.slug = candidate
  end
end

