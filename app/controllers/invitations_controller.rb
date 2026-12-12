class InvitationsController < ApplicationController
  allow_unauthenticated_access only: %i[show accept]

  before_action :set_organization, only: %i[create destroy]
  before_action :authorize_admin!, only: %i[create destroy]
  before_action :set_invitation_by_token, only: %i[show accept]

  def create
    @invitation = @organization.invitations.new(invitation_params)
    @invitation.invited_by = Current.user

    if @invitation.save
      InvitationMailer.invite_email(@invitation).deliver_later
      redirect_to organization_memberships_path(@organization), notice: "Invitation sent to #{@invitation.email}."
    else
      redirect_to organization_memberships_path(@organization), alert: @invitation.errors.full_messages.to_sentence
    end
  end

  def destroy
    @invitation = @organization.invitations.find(params[:id])
    @invitation.destroy
    redirect_to organization_memberships_path(@organization), notice: "Invitation revoked."
  end

  def show
    if @invitation.accepted?
      redirect_to root_path, notice: "This invitation has already been accepted."
    elsif @invitation.expired?
      redirect_to root_path, alert: "This invitation has expired."
    end
  end

  def accept
    if @invitation.expired?
      redirect_to root_path, alert: "This invitation has expired."
      return
    end

    if @invitation.accepted?
      redirect_to root_path, notice: "This invitation has already been accepted."
      return
    end

    unless Current.user
      session[:pending_invitation_token] = @invitation.token
      redirect_to new_registration_path, notice: "Please create an account or sign in to accept the invitation."
      return
    end

    if @invitation.accept!(Current.user)
      session[:organization_id] = @invitation.organization_id
      session.delete(:pending_invitation_token)
      redirect_to root_path, notice: "Welcome to #{@invitation.organization.name}!"
    else
      redirect_to root_path, alert: "Could not accept invitation."
    end
  end

  private

  def set_organization
    @organization = Current.user.organizations.find(params[:organization_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Organization not found or access denied."
  end

  def set_invitation_by_token
    @invitation = Invitation.find_by!(token: params[:token])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Invitation not found."
  end

  def authorize_admin!
    unless @organization.admin?(Current.user)
      redirect_to organization_memberships_path(@organization), alert: "You do not have permission to invite members."
    end
  end

  def invitation_params
    params.require(:invitation).permit(:email, :role)
  end
end

