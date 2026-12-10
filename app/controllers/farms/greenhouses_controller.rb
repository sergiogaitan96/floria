class Farms::GreenhousesController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_farm
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @farm, to: :read?, with: FarmPolicy
    @pagy, @greenhouses = pagy(:offset, authorized_scope(@farm.greenhouses, type: :active_record_relation, as: :read, with: GreenhousePolicy).order(:id).preload(:beds), limit: PAGE_LIMIT)
    new_greenhouse = @farm.greenhouses.build
    @can_create_greenhouses = allowed_to?(:manage?, new_greenhouse, with: GreenhousePolicy)
  end

  def new
    authorize! @farm, to: :read?, with: FarmPolicy
    @greenhouse = @farm.greenhouses.build
    authorize! @greenhouse, to: :manage?, with: GreenhousePolicy
  end

  def create
    authorize! @farm, to: :read?, with: FarmPolicy
    @greenhouse = @farm.greenhouses.build(greenhouse_params)
    authorize! @greenhouse, to: :manage?, with: GreenhousePolicy
    if @greenhouse.save
      redirect_to farm_greenhouses_path(@farm), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_farm
    @farm = authorized_scope(Farm.all, type: :active_record_relation, as: :read, with: FarmPolicy).preload({grower: :memberships}).find(params.expect(:farm_id))
  end

  def greenhouse_params
    params.expect(greenhouse: [:identifier])
  end
end
