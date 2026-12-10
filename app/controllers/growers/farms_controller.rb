class Growers::FarmsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_grower
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @grower, to: :read?, with: GrowerPolicy
    @pagy, @farms = pagy(:offset, authorized_scope(@grower.farms, type: :active_record_relation, as: :read, with: FarmPolicy).order(:id), limit: PAGE_LIMIT)
    new_farm = @grower.farms.build
    @can_create_farms = allowed_to?(:manage?, new_farm, with: FarmPolicy)
  end

  def new
    authorize! @grower, to: :read?, with: GrowerPolicy
    @farm = @grower.farms.build
    authorize! @farm, to: :manage?, with: FarmPolicy
  end

  def create
    authorize! @grower, to: :read?, with: GrowerPolicy
    @farm = @grower.farms.build(farm_params)
    authorize! @farm, to: :manage?, with: FarmPolicy
    if @farm.save
      redirect_to farm_path(@farm), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_grower
    @grower = authorized_scope(Grower.all, type: :active_record_relation, as: :read, with: GrowerPolicy).preload(:memberships).find(params.expect(:grower_id))
  end

  def farm_params
    params.expect(farm: [:name, :location, :lat, :lon])
  end
end
