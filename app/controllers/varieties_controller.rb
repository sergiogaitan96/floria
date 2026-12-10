class VarietiesController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_variety, only: %i[edit update destroy]
  verify_authorized
  skip_verify_authorized only: %i[index]
  verify_authorized_scoped only: %i[index show]

  def index
    relation = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy).by_name.preload({grower: :memberships})
    @pagy, @varieties = pagy(:offset, relation, limit: PAGE_LIMIT)
    grower = current_account.grower
    @new_variety_grower = grower if grower && allowed_to?(:manage?, Variety.new(grower:), with: VarietyPolicy)
  end

  def show
    @variety = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy).preload({grower: :memberships}).find(params.expect(:id))
    authorize! @variety, to: :read?, with: VarietyPolicy
    @crops_pagy, @crops = pagy(:countless, authorized_scope(@variety.crops, type: :active_record_relation, as: :read, with: CropPolicy).newest_planting_first.preload({bed: {greenhouse: {farm: {grower: :memberships}}}}), page: 1, limit: 5)
    load_rollup
  end

  def edit
    authorize! @variety, to: :manage?, with: VarietyPolicy
  end

  def update
    authorize! @variety, to: :manage?, with: VarietyPolicy
    if @variety.update(variety_params)
      redirect_to variety_path(@variety), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @variety, to: :destroy?, with: VarietyPolicy
    @variety.destroy!
    redirect_to varieties_path, status: :see_other,
      success: t(".success", descriptor: @variety.name.truncate(60))
  rescue ActiveRecord::RecordNotDestroyed => error
    redirect_to varieties_path, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  private

  ROLLUP_WEEKS_BACK = 8
  ROLLUP_WEEKS_AHEAD = 12

  def load_rollup
    crops = authorized_scope(@variety.crops, type: :active_record_relation, as: :read, with: CropPolicy)
    summary = YieldSummary.new(crops)
    this_week = Date.current.beginning_of_week
    @rollup_weeks = summary.weeks(within: (this_week - ROLLUP_WEEKS_BACK.weeks)..(this_week + ROLLUP_WEEKS_AHEAD.weeks))
    @rollup_bed_labels = crops.preload(:bed).to_h { |crop| [crop.id, crop.bed.identifier] }
    @rollup_stats = [
      {label: t("yields.variety.expected_next_two_weeks"),
       value: t("yields.stems", count: summary.expected_between(this_week..(this_week + 13)),
         stems: helpers.number_with_delimiter(summary.expected_between(this_week..(this_week + 13)))),
       hint: t("yields.variety.all_beds_p50")},
      {label: t("yields.variety.cut_so_far"),
       value: t("yields.stems", count: summary.cut_total, stems: helpers.number_with_delimiter(summary.cut_total)),
       hint: t("yields.variety.all_grades")},
      {label: t("yields.variety.beds"), value: @rollup_bed_labels.values.uniq.size,
       hint: @rollup_bed_labels.values.uniq.sort.join(", ").presence}
    ]
  end

  def set_variety
    @variety = authorized_scope(Variety.all, type: :active_record_relation, as: :manage, with: VarietyPolicy).preload({grower: :memberships}).find(params.expect(:id))
  end

  def variety_params
    params.expect(variety: [:name, :flower_type, :color, :notes])
  end
end
