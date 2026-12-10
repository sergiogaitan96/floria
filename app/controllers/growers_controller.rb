class GrowersController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate, only: %i[index show edit update]
  before_action :authorize_administer, only: %i[new create destroy]
  before_action :set_grower, only: %i[edit update]
  verify_authorized
  skip_verify_authorized only: %i[index]
  verify_authorized_scoped only: %i[index show]

  def index
    relation = authorized_scope(Grower.all, type: :active_record_relation, as: :read, with: GrowerPolicy).order(:id).preload(:memberships)
    @pagy, @growers = pagy(:offset, relation, limit: PAGE_LIMIT)
  end

  def show
    @grower = authorized_scope(Grower.all, type: :active_record_relation, as: :read, with: GrowerPolicy).preload(:memberships).find(params.expect(:id))
    authorize! @grower, to: :read?, with: GrowerPolicy
    @farms_pagy, @farms = pagy(:countless, authorized_scope(@grower.farms, type: :active_record_relation, as: :read, with: FarmPolicy).order(:id), page: 1, limit: 5)
    @varieties_pagy, @varieties = pagy(:countless, authorized_scope(@grower.varieties, type: :active_record_relation, as: :read, with: VarietyPolicy).order(:id), page: 1, limit: 5)
    @memberships_pagy, @memberships = pagy(:countless, authorized_scope(@grower.memberships, type: :active_record_relation, as: :read, with: MembershipPolicy).order(:id).preload(:user), page: 1, limit: 5)
    new_farm = @grower.farms.build
    @can_create_farms = allowed_to?(:manage?, new_farm, with: FarmPolicy)
    new_variety = @grower.varieties.build
    @can_create_varieties = allowed_to?(:manage?, new_variety, with: VarietyPolicy)
    @can_create_memberships = allowed_to?(:administer?, current_account, with: UserPolicy)
  end

  def new
    @grower = Grower.new
  end

  def create
    @grower = Grower.new(grower_params)
    if @grower.save
      redirect_to grower_path(@grower), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    authorize! @grower, to: :manage?, with: GrowerPolicy
  end

  def update
    authorize! @grower, to: :manage?, with: GrowerPolicy
    if @grower.update(grower_params)
      redirect_to grower_path(@grower), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @grower = Grower.find(params.expect(:id))
    @grower.destroy!
    redirect_to growers_path, status: :see_other,
      success: t(".success", descriptor: @grower.name.truncate(60))
  rescue ActiveRecord::RecordNotDestroyed => error
    redirect_to growers_path, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  private

  def authorize_administer
    authorize! current_account, to: :administer?, with: UserPolicy
  end

  def set_grower
    @grower = authorized_scope(Grower.all, type: :active_record_relation, as: :manage, with: GrowerPolicy).preload(:memberships).find(params.expect(:id))
  end

  def grower_params
    params.expect(grower: [:name])
  end
end
