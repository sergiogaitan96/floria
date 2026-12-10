class CropsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate, only: %i[index show edit update destroy]
  before_action :set_crop, only: %i[edit update destroy edit_variety_options]
  verify_authorized
  skip_verify_authorized only: %i[index]
  verify_authorized_scoped only: %i[index show]

  def index
    relation = authorized_scope(Crop.all, type: :active_record_relation, as: :read, with: CropPolicy).newest_planting_first.preload({bed: {greenhouse: {farm: {grower: :memberships}}}}, {variety: {grower: :memberships}})
    @pagy, @crops = pagy(:offset, relation, limit: PAGE_LIMIT)
    load_overview
  end

  def show
    @crop = authorized_scope(Crop.all, type: :active_record_relation, as: :read, with: CropPolicy).preload({bed: {greenhouse: {farm: {grower: :memberships}}}}, {variety: {grower: :memberships}}).find(params.expect(:id))
    authorize! @crop, to: :read?, with: CropPolicy
    @forecasts_pagy, @forecasts = pagy(:countless, authorized_scope(@crop.forecasts, type: :active_record_relation, as: :read, with: ForecastPolicy).by_target_week, page: 1, limit: 5)
    @harvests_pagy, @harvests = pagy(:countless, authorized_scope(@crop.harvests, type: :active_record_relation, as: :read, with: HarvestPolicy).newest_first, page: 1, limit: 5)
    @scans_pagy, @scans = pagy(:countless, authorized_scope(@crop.scans, type: :active_record_relation, as: :read, with: ScanPolicy).newest_first, page: 1, limit: 5)
    new_forecast = @crop.forecasts.build
    @can_create_forecasts = allowed_to?(:manage?, new_forecast, with: ForecastPolicy)
    new_harvest = @crop.harvests.build
    new_harvest.recorded_by = current_account
    @can_create_harvests = allowed_to?(:record?, new_harvest, with: HarvestPolicy)
    new_scan = @crop.scans.build
    new_scan.captured_by = current_account
    @can_create_scans = allowed_to?(:record?, new_scan, with: ScanPolicy)
    load_yield_summary
  end

  def edit
    authorize! @crop, to: :manage?, with: CropPolicy
    load_reference_options
  end

  def update
    authorize! @crop, to: :manage?, with: CropPolicy
    @crop.variety = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy).find(crop_params[:variety_id]) if crop_params[:variety_id].present?
    if @crop.update(crop_params)
      redirect_to crop_path(@crop), status: :see_other,
        success: t(".success")
    else
      load_reference_options
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @crop, to: :destroy?, with: CropPolicy
    @crop.destroy!
    redirect_to crops_path, status: :see_other,
      success: t(".success")
  rescue ActiveRecord::RecordNotDestroyed => error
    redirect_to crops_path, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  # Create and update find each submitted ID through this same scope; keep the two in step.
  def edit_variety_options
    authorize! @crop, to: :manage?, with: CropPolicy
    pattern = "%#{Variety.sanitize_sql_like(params[:q].to_s.delete("\0"))}%"
    varieties = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy)
      .where(Variety.arel_table[:name].matches(pattern))
      .order(name: :asc, id: :asc).limit(20)
    render json: varieties.pluck(:name, :id).map { |label, value| {label:, value:} }
  end

  private

  def load_overview
    readable = authorized_scope(Crop.all, type: :active_record_relation, as: :read, with: CropPolicy)
    summary = YieldSummary.new(readable)
    this_week = Date.current.beginning_of_week
    last_week = this_week - 1.week
    expected = summary.week(this_week).p50.to_i
    cut = summary.week(last_week).cut
    waiting = authorized_scope(Scan.all, type: :active_record_relation, as: :read, with: ScanPolicy)
      .where(status: %w[uploaded processing]).count
    @overview_stats = [
      {label: t("yields.overview.expected_this_week"),
       value: t("yields.stems", count: expected, stems: helpers.number_with_delimiter(expected)),
       hint: t("yields.overview.week_of_all_crops", date: l(this_week, format: :short))},
      {label: t("yields.overview.cut_last_week"),
       value: t("yields.stems", count: cut, stems: helpers.number_with_delimiter(cut)),
       hint: t("yields.overview.range_all_grades", from: l(last_week, format: :short), to: l(last_week.end_of_week, format: :short))},
      {label: t("yields.overview.scans_waiting"), value: waiting, hint: t("yields.overview.scans_waiting_hint")}
    ]
  end

  def load_yield_summary
    summary = YieldSummary.new(Crop.where(id: @crop.id))
    @weeks = summary.weeks
    @weeks_scale = summary.scale_for(@weeks)
    @latest_analyzed_scan = authorized_scope(@crop.scans, type: :active_record_relation, as: :read, with: ScanPolicy)
      .processed.where.not(stems_ready_to_cut: nil).newest_first.first
  end

  def set_crop
    @crop = authorized_scope(Crop.all, type: :active_record_relation, as: :manage, with: CropPolicy).preload({bed: {greenhouse: {farm: {grower: :memberships}}}}).find(params.expect(:id))
  end

  def crop_params
    params.expect(crop: [:variety_id, :planting_date, :ending_date, :planted_area_m2, :notes])
  end

  def load_reference_options
    @crop_variety_id_options = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy)
      .where(id: @crop.variety_id).pluck(:name, :id)
  end
end
