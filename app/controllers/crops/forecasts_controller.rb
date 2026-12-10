class Crops::ForecastsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_crop
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @crop, to: :read?, with: CropPolicy
    @pagy, @forecasts = pagy(:offset, authorized_scope(@crop.forecasts, type: :active_record_relation, as: :read, with: ForecastPolicy).by_target_week, limit: PAGE_LIMIT)
    new_forecast = @crop.forecasts.build
    @can_create_forecasts = allowed_to?(:manage?, new_forecast, with: ForecastPolicy)
  end

  def new
    authorize! @crop, to: :read?, with: CropPolicy
    @forecast = @crop.forecasts.build
    authorize! @forecast, to: :manage?, with: ForecastPolicy
  end

  def create
    authorize! @crop, to: :read?, with: CropPolicy
    @forecast = @crop.forecasts.build(forecast_params)
    authorize! @forecast, to: :manage?, with: ForecastPolicy
    if @forecast.save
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

  def forecast_params
    params.expect(forecast: [:target_week, :stems_p10, :stems_p50, :stems_p90, :issued_on, :model_version])
  end
end
