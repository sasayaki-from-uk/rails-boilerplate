class MembershipsController < ApplicationController
  before_action :set_organization
  before_action :authorize_admin!, only: %i[update]
  before_action :set_membership, only: %i[update destroy]

  def index
    @memberships = @organization.memberships.includes(:user).order(created_at: :asc)
    @invitations = @organization.invitations.pending.order(created_at: :desc)
    @new_invitation = @organization.invitations.new
  end

  def update
    if @membership.update(membership_params)
      redirect_to organization_memberships_path(@organization), notice: "Role updated for #{@membership.user.email_address}."
    else
      redirect_to organization_memberships_path(@organization), alert: @membership.errors.full_messages.to_sentence
    end
  end

  def destroy
    # Allow user to leave org themselves, or allow admin to remove someone else
    is_leaving = @membership.user_id == Current.user.id

    unless is_leaving || @organization.admin?(Current.user)
      redirect_to organization_memberships_path(@organization), alert: "You do not have permission to remove members."
      return
    end

    if @membership.destroy
      if is_leaving
        session.delete(:organization_id)
        redirect_to root_path, notice: "You have left #{@organization.name}."
      else
        redirect_to organization_memberships_path(@organization), notice: "Member removed from #{@organization.name}."
      end
    else
      redirect_to organization_memberships_path(@organization), alert: @membership.errors.full_messages.to_sentence
    end
  end

  private

  def set_organization
    @organization = if params[:organization_id]
      Current.user.organizations.find(params[:organization_id])
    else
      Current.organization
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Organization not found or you do not have access."
  end

  def set_membership
    @membership = @organization.memberships.find(params[:id])
  end

  def authorize_admin!
    unless @organization.admin?(Current.user)
      redirect_to organization_memberships_path(@organization), alert: "You must be an admin to perform this action."
    end
  end

  def membership_params
    params.require(:membership).permit(:role)
  end
end

