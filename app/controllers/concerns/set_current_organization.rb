module SetCurrentOrganization
  extend ActiveSupport::Concern

  included do
    before_action :set_current_organization
    helper_method :current_organization
  end

  private

  def set_current_organization
    resume_session if respond_to?(:resume_session, true)
    return unless Current.user

    Current.organization = find_current_organization
    session[:organization_id] = Current.organization&.id
  end

  def find_current_organization
    # 1. Resolve from custom header if present (JWT / API requests)
    if (org_slug = request.headers["X-Organization-Slug"])
      org = Current.user.organizations.find_by(slug: org_slug)
      return org if org
    end

    # 2. Resolve from session if set and user is still an active member
    if session[:organization_id].present?
      org = Current.user.organizations.find_by(id: session[:organization_id])
      return org if org
    end

    # 3. Fallback: User's personal organization or first accessible organization
    Current.user.personal_organization || Current.user.organizations.first
  end

  def current_organization
    Current.organization
  end
end

