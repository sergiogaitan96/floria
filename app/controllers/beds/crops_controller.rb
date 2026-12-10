class Beds::CropsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate, only: %i[index new create]
  before_action :set_bed
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @bed, to: :read?, with: BedPolicy
    @pagy, @crops = pagy(:offset, authorized_scope(@bed.crops, type: :active_record_relation, as: :read, with: CropPolicy).newest_planting_first.preload({variety: {grower: :memberships}}), limit: PAGE_LIMIT)
    new_crop = @bed.crops.build
    @can_create_crops = allowed_to?(:manage?, new_crop, with: CropPolicy)
  end

  def new
    authorize! @bed, to: :read?, with: BedPolicy
    @crop = @bed.crops.build
    authorize! @crop, to: :manage?, with: CropPolicy
    load_reference_options
  end

  def create
    authorize! @bed, to: :read?, with: BedPolicy
    @crop = @bed.crops.build(crop_params)
    authorize! @crop, to: :manage?, with: CropPolicy
    @crop.variety = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy).find(crop_params[:variety_id]) if crop_params[:variety_id].present?
    if @crop.save
      redirect_to bed_crops_path(@bed), status: :see_other,
        success: t(".success")
    else
      load_reference_options
      render :new, status: :unprocessable_content
    end
  end

  # Create and update find each submitted ID through this same scope; keep the two in step.
  def new_variety_options
    authorize! @bed, to: :read?, with: BedPolicy
    @crop = @bed.crops.build
    authorize! @crop, to: :manage?, with: CropPolicy
    pattern = "%#{Variety.sanitize_sql_like(params[:q].to_s.delete("\0"))}%"
    varieties = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy)
      .where(Variety.arel_table[:name].matches(pattern))
      .order(name: :asc, id: :asc).limit(20)
    render json: varieties.pluck(:name, :id).map { |label, value| {label:, value:} }
  end

  private

  def set_bed
    @bed = authorized_scope(Bed.all, type: :active_record_relation, as: :read, with: BedPolicy).preload({greenhouse: {farm: {grower: :memberships}}}).find(params.expect(:bed_id))
  end

  def crop_params
    params.expect(crop: [:variety_id, :planting_date, :ending_date, :planted_area_m2, :notes])
  end

  def load_reference_options
    @crop_variety_id_options = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy)
      .where(id: @crop.variety_id).pluck(:name, :id)
  end
end
