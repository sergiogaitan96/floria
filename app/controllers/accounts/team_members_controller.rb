# Owners add field staff to their grower's team and remove them, from the Account page.
class Accounts::TeamMembersController < ApplicationController
  before_action :authenticate
  before_action :set_grower, only: %i[new create]
  verify_authorized

  def new
    authorize! @grower, to: :manage?, with: GrowerPolicy
    @invitation = StaffInvitation.new(grower: @grower, language: current_account.language)
  end

  def create
    authorize! @grower, to: :manage?, with: GrowerPolicy
    @invitation = StaffInvitation.new(grower: @grower, **invitation_params.to_h.symbolize_keys)
    if @invitation.save
      redirect_to account_path, status: :see_other, success: t(".success", name: @invitation.member.name)
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    membership = authorized_scope(Membership.all, type: :active_record_relation, as: :remove, with: MembershipPolicy)
      .preload(:user).find(params.expect(:id))
    authorize! membership, to: :remove?, with: MembershipPolicy
    membership.destroy!
    redirect_to account_path, status: :see_other, success: t(".success", name: membership.user.name)
  end

  private

  def set_grower
    @grower = current_account.grower
    raise ActiveRecord::RecordNotFound unless @grower
  end

  def invitation_params
    params.expect(staff_invitation: [:name, :email, :temporary_password, :language])
  end
end
