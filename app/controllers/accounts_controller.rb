class AccountsController < ApplicationController
  before_action :authenticate
  before_action :set_account
  verify_authorized except: :show

  TEAM_LIMIT = 100

  def show
    @grower = @user.grower
    return unless @grower

    @team = authorized_scope(@grower.memberships, type: :active_record_relation, as: :read, with: MembershipPolicy)
      .joins(:user).preload(:user).order(:role, User.arel_table[:name], :id).limit(TEAM_LIMIT)
    @can_add_staff = allowed_to?(:manage?, @grower, with: GrowerPolicy)
  end

  def edit
    authorize! @user, to: :update?, with: UserPolicy
  end

  def update
    authorize! @user, to: :update?, with: UserPolicy
    if @user.update(update_user_params)
      redirect_to account_path, status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_account
    @user = current_account
  end

  def update_user_params
    params.expect(user: [:name, :language])
  end
end
