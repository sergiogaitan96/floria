class Growers::MembershipsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :authorize_administer, only: %i[new create]
  before_action :set_grower
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @grower, to: :read?, with: GrowerPolicy
    @pagy, @memberships = pagy(:offset, authorized_scope(@grower.memberships, type: :active_record_relation, as: :read, with: MembershipPolicy).order(:id).preload(:user), limit: PAGE_LIMIT)
    @can_create_memberships = allowed_to?(:administer?, current_account, with: UserPolicy)
  end

  def new
    authorize! @grower, to: :read?, with: GrowerPolicy
    @membership = @grower.memberships.build
  end

  def create
    authorize! @grower, to: :read?, with: GrowerPolicy
    @membership = @grower.memberships.build(membership_params)
    @membership.user = User.find_by(email: membership_params[:user_email].to_s.strip.downcase) if membership_params[:user_email].present?
    if @membership.save
      redirect_to grower_memberships_path(@grower), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def authorize_administer
    authorize! current_account, to: :administer?, with: UserPolicy
  end

  def set_grower
    @grower = authorized_scope(Grower.all, type: :active_record_relation, as: :read, with: GrowerPolicy).preload(:memberships).find(params.expect(:grower_id))
  end

  def membership_params
    params.expect(membership: [:user_email, :role])
  end
end
