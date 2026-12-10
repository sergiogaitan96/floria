class Greenhouses::BedsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_greenhouse
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @greenhouse, to: :read?, with: GreenhousePolicy
    @pagy, @beds = pagy(:offset, authorized_scope(@greenhouse.beds, type: :active_record_relation, as: :read, with: BedPolicy).order(:id), limit: PAGE_LIMIT)
    new_bed = @greenhouse.beds.build
    @can_create_beds = allowed_to?(:manage?, new_bed, with: BedPolicy)
  end

  def new
    authorize! @greenhouse, to: :read?, with: GreenhousePolicy
    @bed = @greenhouse.beds.build
    authorize! @bed, to: :manage?, with: BedPolicy
  end

  def create
    authorize! @greenhouse, to: :read?, with: GreenhousePolicy
    @bed = @greenhouse.beds.build(bed_params)
    authorize! @bed, to: :manage?, with: BedPolicy
    if @bed.save
      redirect_to greenhouse_beds_path(@greenhouse), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_greenhouse
    @greenhouse = authorized_scope(Greenhouse.all, type: :active_record_relation, as: :read, with: GreenhousePolicy).preload({farm: {grower: :memberships}}).find(params.expect(:greenhouse_id))
  end

  def bed_params
    params.expect(bed: [:identifier, :area_m2])
  end
end
