class GreenhousePolicy < ApplicationPolicy
  def manage?
    user&.id.present? && allowed_to?(:manage?, record&.farm, with: FarmPolicy)
  end

  def read?
    user&.id.present? && allowed_to?(:read?, record&.farm, with: FarmPolicy)
  end

  alias_rule :destroy?, to: :manage?

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(farm_id: authorized_scope(Farm.all, as: :manage, with: FarmPolicy))
    else
      relation.none
    end
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(farm_id: authorized_scope(Farm.all, as: :read, with: FarmPolicy))
    else
      relation.none
    end
  end
end
