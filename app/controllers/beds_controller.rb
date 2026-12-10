class BedsController < ApplicationController
  before_action :authenticate
  before_action :set_bed, only: %i[edit update destroy]
  verify_authorized
  verify_authorized_scoped only: %i[show]

  def show
    @bed = authorized_scope(Bed.all, type: :active_record_relation, as: :read, with: BedPolicy).preload({greenhouse: {farm: {grower: :memberships}}}).find(params.expect(:id))
    authorize! @bed, to: :read?, with: BedPolicy
    @crops_pagy, @crops = pagy(:countless, authorized_scope(@bed.crops, type: :active_record_relation, as: :read, with: CropPolicy).newest_planting_first.preload({variety: {grower: :memberships}}), page: 1, limit: 5)
    new_crop = @bed.crops.build
    @can_create_crops = allowed_to?(:manage?, new_crop, with: CropPolicy)
    load_season_summary
  end

  def edit
    authorize! @bed, to: :manage?, with: BedPolicy
  end

  def update
    authorize! @bed, to: :manage?, with: BedPolicy
    if @bed.update(bed_params)
      redirect_to bed_path(@bed), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @bed, to: :destroy?, with: BedPolicy
    destination = allowed_to?(:read?, @bed.greenhouse, with: GreenhousePolicy) ? greenhouse_path(@bed.greenhouse) : root_path
    @bed.destroy!
    redirect_to destination, status: :see_other,
      success: t(".success", descriptor: @bed.identifier.truncate(60))
  rescue ActiveRecord::RecordNotDestroyed => error
    redirect_to destination, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  private

  # This season: the bed's crops whose harvest has not ended yet.
  def load_season_summary
    ending = Crop.arel_table[:ending_date]
    current = authorized_scope(@bed.crops, type: :active_record_relation, as: :read, with: CropPolicy)
      .where(ending.eq(nil).or(ending.gteq(Date.current)))
    summary = YieldSummary.new(current)
    cut = summary.cut_through(Date.current)
    @season_stats = [
      {label: t("yields.bed.forecast_to_date"),
       value: t("yields.stems", count: summary.expected_through(Date.current), stems: helpers.number_with_delimiter(summary.expected_through(Date.current)))},
      {label: t("yields.bed.cut_to_date"), value: t("yields.stems", count: cut, stems: helpers.number_with_delimiter(cut))},
      {label: t("yields.bed.stems_per_m2"),
       value: @bed.area_m2.to_d.positive? ? helpers.number_with_precision(cut / @bed.area_m2, precision: 1) : t("shared.values.missing")},
      {label: t("yields.bed.premium_share"),
       value: summary.premium_share ? helpers.number_to_percentage(summary.premium_share * 100, precision: 0) : t("shared.values.missing")}
    ]
  end

  def set_bed
    @bed = authorized_scope(Bed.all, type: :active_record_relation, as: :manage, with: BedPolicy).preload({greenhouse: {farm: {grower: :memberships}}}).find(params.expect(:id))
  end

  def bed_params
    params.expect(bed: [:identifier, :area_m2])
  end
end
