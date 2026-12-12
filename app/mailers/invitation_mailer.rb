class InvitationMailer < ApplicationMailer
  def invite_email(invitation)
    @invitation = invitation
    @organization = invitation.organization
    @invited_by = invitation.invited_by

    mail(
      to: @invitation.email,
      subject: "You've been invited to join #{@organization.name}"
    )
  end
end

