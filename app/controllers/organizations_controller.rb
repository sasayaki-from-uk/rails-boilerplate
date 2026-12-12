class OrganizationsController < ApplicationController
  before_action :set_organization, only: %i[edit update destroy switch]
  before_action :authorize_admin!, only: %i[edit update destroy]

  def index
    @organizations = Current.user.organizations.order(created_at: :desc)
  end

  def new
    @organization = Organization.new
  end

  def create
    @organization = Organization.new(organization_params)

    if @organization.save
      @organization.memberships.create!(user: Current.user, role: "owner")
      session[:organization_id] = @organization.id
      redirect_to root_path, notice: "Organization '#{@organization.name}' was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @organization.update(organization_params)
      redirect_to edit_organization_path(@organization), notice: "Organization settings updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @organization.personal?
      redirect_to organizations_path, alert: "You cannot delete your personal organization."
      return
    end

    @organization.destroy
    session.delete(:organization_id)
    redirect_to organizations_path, notice: "Organization was successfully deleted."
  end

  def switch
    session[:organization_id] = @organization.id
    redirect_back fallback_location: root_path, notice: "Switched to #{@organization.name}"
  end

  private

  def set_organization
    @organization = Current.user.organizations.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Organization not found or you do not have access."
  end

  def authorize_admin!
    unless @organization.admin?(Current.user)
      redirect_to root_path, alert: "You do not have permission to manage this organization."
    end
  end

  def organization_params
    params.require(:organization).permit(:name)
  end
end

