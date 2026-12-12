class RegistrationsController < ApplicationController
  allow_unauthenticated_access

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      start_new_session_for @user
      process_pending_invitation_for(@user)
      redirect_to root_path, notice: "Successfully signed up!"
    else
      render :new
    end
  end

  private

  def user_params
    params.require(:user).permit(:email_address, :password, :password_confirmation)
  end

  def process_pending_invitation_for(user)
    if session[:pending_invitation_token].present?
      invitation = Invitation.pending.find_by(token: session.delete(:pending_invitation_token))
      if invitation&.accept!(user)
        session[:organization_id] = invitation.organization_id
        return
      end
    end

    # Also auto-accept any pending invitations matching user email
    Invitation.pending.where(email: user.email_address).find_each do |invitation|
      invitation.accept!(user)
    end
  end
end