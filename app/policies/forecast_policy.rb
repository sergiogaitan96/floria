class ForecastPolicy < ApplicationPolicy
  def manage?
    user&.id.present? && allowed_to?(:manage?, record&.crop, with: CropPolicy)
  end

  def read?
    user&.id.present? && allowed_to?(:read?, record&.crop, with: CropPolicy)
  end

  alias_rule :destroy?, to: :manage?

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(crop_id: authorized_scope(Crop.all, as: :manage, with: CropPolicy))
    else
      relation.none
    end
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(crop_id: authorized_scope(Crop.all, as: :read, with: CropPolicy))
    else
      relation.none
    end
  end
end
