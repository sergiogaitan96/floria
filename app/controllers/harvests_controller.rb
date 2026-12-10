class HarvestsController < ApplicationController
  before_action :authenticate
  before_action :set_harvest, only: %i[edit update destroy]
  verify_authorized

  def show
    @harvest = authorized_scope(Harvest.all, type: :active_record_relation, as: :read, with: HarvestPolicy).preload({crop: [{bed: {greenhouse: {farm: {grower: :memberships}}}}, :variety]}, :recorded_by).find(params.expect(:id))
    authorize! @harvest, to: :read?, with: HarvestPolicy
  end

  def edit
    authorize! @harvest, to: :manage?, with: HarvestPolicy
  end

  def update
    authorize! @harvest, to: :manage?, with: HarvestPolicy
    if @harvest.update(harvest_params)
      redirect_to crop_path(@harvest.crop_id), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @harvest, to: :destroy?, with: HarvestPolicy
    destination = crop_path(@harvest.crop_id)
    @harvest.destroy!
    redirect_to destination, status: :see_other,
      success: t(".success")
  end

  private

  def set_harvest
    @harvest = authorized_scope(Harvest.all, type: :active_record_relation, as: :manage, with: HarvestPolicy).preload({crop: {bed: {greenhouse: {farm: {grower: :memberships}}}}}).find(params.expect(:id))
  end

  def harvest_params
    params.expect(harvest: [:harvest_date, :grade, :stems, :notes])
  end
end
