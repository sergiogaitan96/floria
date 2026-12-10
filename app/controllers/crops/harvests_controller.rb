class Crops::HarvestsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_crop
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @crop, to: :read?, with: CropPolicy
    @pagy, @harvests = pagy(:offset, authorized_scope(@crop.harvests, type: :active_record_relation, as: :read, with: HarvestPolicy).newest_first, limit: PAGE_LIMIT)
    new_harvest = @crop.harvests.build
    new_harvest.recorded_by = current_account
    @can_create_harvests = allowed_to?(:record?, new_harvest, with: HarvestPolicy)
  end

  def new
    authorize! @crop, to: :read?, with: CropPolicy
    @harvest = @crop.harvests.build
    @harvest.recorded_by = current_account
    authorize! @harvest, to: :record?, with: HarvestPolicy
  end

  def create
    authorize! @crop, to: :read?, with: CropPolicy
    @harvest = @crop.harvests.build(harvest_params)
    @harvest.recorded_by = current_account
    authorize! @harvest, to: :record?, with: HarvestPolicy
    if @harvest.save
      redirect_to crop_path(@crop), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_crop
    @crop = authorized_scope(Crop.all, type: :active_record_relation, as: :read, with: CropPolicy).preload({bed: {greenhouse: {farm: {grower: :memberships}}}}).find(params.expect(:crop_id))
  end

  def harvest_params
    params.expect(harvest: [:harvest_date, :grade, :stems, :notes])
  end
end
