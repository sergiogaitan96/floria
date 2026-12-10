class Growers::VarietiesController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_grower
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @grower, to: :read?, with: GrowerPolicy
    @pagy, @varieties = pagy(:offset, authorized_scope(@grower.varieties, type: :active_record_relation, as: :read, with: VarietyPolicy).order(:id), limit: PAGE_LIMIT)
    new_variety = @grower.varieties.build
    @can_create_varieties = allowed_to?(:manage?, new_variety, with: VarietyPolicy)
  end

  def new
    authorize! @grower, to: :read?, with: GrowerPolicy
    @variety = @grower.varieties.build
    authorize! @variety, to: :manage?, with: VarietyPolicy
  end

  def create
    authorize! @grower, to: :read?, with: GrowerPolicy
    @variety = @grower.varieties.build(variety_params)
    authorize! @variety, to: :manage?, with: VarietyPolicy
    if @variety.save
      redirect_to variety_path(@variety), status: :see_other,
        success: t(".success")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_grower
    @grower = authorized_scope(Grower.all, type: :active_record_relation, as: :read, with: GrowerPolicy).preload(:memberships).find(params.expect(:grower_id))
  end

  def variety_params
    params.expect(variety: [:name, :flower_type, :color, :notes])
  end
end
