class VarietyPolicy < ApplicationPolicy
  def manage?
    user&.id.present? && allowed_to?(:manage?, record&.grower, with: GrowerPolicy)
  end

  def read?
    user&.id.present? && allowed_to?(:read?, record&.grower, with: GrowerPolicy)
  end

  alias_rule :destroy?, to: :manage?

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(grower_id: authorized_scope(Grower.all, as: :manage, with: GrowerPolicy))
    else
      relation.none
    end
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(grower_id: authorized_scope(Grower.all, as: :read, with: GrowerPolicy))
    else
      relation.none
    end
  end
end
