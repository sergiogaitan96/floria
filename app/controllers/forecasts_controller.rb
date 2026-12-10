class ForecastsController < ApplicationController
  before_action :authenticate
  before_action :set_forecast, only: %i[edit update destroy]
  verify_authorized

  def show
    @forecast = authorized_scope(Forecast.all, type: :active_record_relation, as: :read, with: ForecastPolicy).preload({crop: [{bed: {greenhouse: {farm: {grower: :memberships}}}}, :variety]}).find(params.expect(:id))
    authorize! @forecast, to: :read?, with: ForecastPolicy
  end

  def edit
    authorize! @forecast, to: :manage?, with: ForecastPolicy
  end

  def update
    authorize! @forecast, to: :manage?, with: ForecastPolicy
    if @forecast.update(forecast_params)
      redirect_to crop_path(@forecast.crop_id), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @forecast, to: :destroy?, with: ForecastPolicy
    destination = crop_path(@forecast.crop_id)
    @forecast.destroy!
    redirect_to destination, status: :see_other,
      success: t(".success")
  end

  private

  def set_forecast
    @forecast = authorized_scope(Forecast.all, type: :active_record_relation, as: :manage, with: ForecastPolicy).preload({crop: {bed: {greenhouse: {farm: {grower: :memberships}}}}}).find(params.expect(:id))
  end

  def forecast_params
    params.expect(forecast: [:target_week, :stems_p10, :stems_p50, :stems_p90, :issued_on, :model_version])
  end
end
