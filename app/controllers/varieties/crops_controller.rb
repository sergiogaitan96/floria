class Varieties::CropsController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate
  before_action :set_variety
  verify_authorized
  verify_authorized_scoped only: %i[index]

  def index
    authorize! @variety, to: :read?, with: VarietyPolicy
    @pagy, @crops = pagy(:offset, authorized_scope(@variety.crops, type: :active_record_relation, as: :read, with: CropPolicy).newest_planting_first.preload({bed: {greenhouse: {farm: {grower: :memberships}}}}), limit: PAGE_LIMIT)
  end

  private

  def set_variety
    @variety = authorized_scope(Variety.all, type: :active_record_relation, as: :read, with: VarietyPolicy).preload({grower: :memberships}).find(params.expect(:variety_id))
  end
end
