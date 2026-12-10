class GreenhousesController < ApplicationController
  before_action :authenticate
  before_action :set_greenhouse, only: %i[edit update destroy]
  verify_authorized
  verify_authorized_scoped only: %i[show]

  def show
    @greenhouse = authorized_scope(Greenhouse.all, type: :active_record_relation, as: :read, with: GreenhousePolicy).preload({farm: {grower: :memberships}}).find(params.expect(:id))
    authorize! @greenhouse, to: :read?, with: GreenhousePolicy
    @beds_pagy, @beds = pagy(:countless, authorized_scope(@greenhouse.beds, type: :active_record_relation, as: :read, with: BedPolicy).order(:id), page: 1, limit: 5)
    new_bed = @greenhouse.beds.build
    @can_create_beds = allowed_to?(:manage?, new_bed, with: BedPolicy)
  end

  def edit
    authorize! @greenhouse, to: :manage?, with: GreenhousePolicy
  end

  def update
    authorize! @greenhouse, to: :manage?, with: GreenhousePolicy
    if @greenhouse.update(greenhouse_params)
      redirect_to greenhouse_path(@greenhouse), status: :see_other,
        success: t(".success")
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @greenhouse, to: :destroy?, with: GreenhousePolicy
    destination = allowed_to?(:read?, @greenhouse.farm, with: FarmPolicy) ? farm_path(@greenhouse.farm) : root_path
    @greenhouse.destroy!
    redirect_to destination, status: :see_other,
      success: t(".success", descriptor: @greenhouse.identifier.truncate(60))
  rescue ActiveRecord::RecordNotDestroyed => error
    redirect_to destination, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end

  private

  def set_greenhouse
    @greenhouse = authorized_scope(Greenhouse.all, type: :active_record_relation, as: :manage, with: GreenhousePolicy).preload({farm: {grower: :memberships}}).find(params.expect(:id))
  end

  def greenhouse_params
    params.expect(greenhouse: [:identifier])
  end
end
