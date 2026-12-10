class FarmsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_farm, only: %i[edit update destroy]
  verify_authorized
  skip_verify_authorized only: %i[index]
  verify_authorized_scoped only: %i[index show]

  def index
    relation = authorized_scope(Farm.all, type: :active_record_relation, as: :read, with: FarmPolicy).order(:id).preload({grower: :memberships})
    @pagy, @farms = pagy(:offset, relation, limit: PAGE_LIMIT)
    grower = current_account.grower
    @new_farm_grower = grower if grower && allowed_to?(:manage?, Farm.new(grower:), with: FarmPolicy)
  end

  def show
    @farm = authorized_scope(Farm.all, type: :active_record_relation, as: :read, with: FarmPolicy).preload({grower: :memberships}).find(params.expect(:id))
    authorize! @farm, to: :read?, with: FarmPolicy
    @greenhouses_pagy, @greenhouses = pagy(:countless, authorized_scope(@farm.greenhouses, type: :active_record_relation, as: :read, with: GreenhousePolicy).order(:id).preload(:beds), page: 1, limit: 5)
    new_greenhouse = @farm.greenhouses.build
    @can_create_greenhouses = allowed_to?(:manage?, new_greenhouse, with: GreenhousePolicy)
  end

  def edit
    authorize! @farm, to: :manage?, with: FarmPolicy
  end

  def update
    authorize! @farm, to: :manage?, with: FarmPolicy
    if @farm.update(farm_params)
      redirect_to farm_path(@farm), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @farm, to: :destroy?, with: FarmPolicy
    @farm.destroy!
    redirect_to farms_path, status: :see_other,
      success: t(".success", descriptor: @farm.name.truncate(60))
  rescue ActiveRecord::RecordNotDestroyed => error
    redirect_to farms_path, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  private

  def set_farm
    @farm = authorized_scope(Farm.all, type: :active_record_relation, as: :manage, with: FarmPolicy).preload({grower: :memberships}).find(params.expect(:id))
  end

  def farm_params
    params.expect(farm: [:name, :location, :lat, :lon])
  end
end
