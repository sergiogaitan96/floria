class MembershipsController < ApplicationController
  before_action :authenticate, only: %i[show]
  before_action :authorize_administer, only: %i[edit update destroy]
  before_action :set_membership, only: %i[edit update destroy]
  verify_authorized

  def show
    @membership = authorized_scope(Membership.all, type: :active_record_relation, as: :read, with: MembershipPolicy).preload({grower: :memberships}, :user).find(params.expect(:id))
    authorize! @membership, to: :read?, with: MembershipPolicy
  end

  def edit
  end

  def update
    if @membership.update(membership_params)
      redirect_to membership_path(@membership), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    destination = allowed_to?(:read?, @membership.grower, with: GrowerPolicy) ? grower_path(@membership.grower) : root_path
    @membership.destroy!
    redirect_to destination, status: :see_other,
      success: t(".success")
  end

  private

  def authorize_administer
    authorize! current_account, to: :administer?, with: UserPolicy
  end

  def set_membership
    @membership = Membership.find(params.expect(:id))
  end

  def membership_params
    params.expect(membership: [:role])
  end
end
