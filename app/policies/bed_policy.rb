class BedPolicy < ApplicationPolicy
  def manage?
    user&.id.present? && allowed_to?(:manage?, record&.greenhouse, with: GreenhousePolicy)
  end

  def read?
    user&.id.present? && allowed_to?(:read?, record&.greenhouse, with: GreenhousePolicy)
  end

  alias_rule :destroy?, to: :manage?

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(greenhouse_id: authorized_scope(Greenhouse.all, as: :manage, with: GreenhousePolicy))
    else
      relation.none
    end
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(greenhouse_id: authorized_scope(Greenhouse.all, as: :read, with: GreenhousePolicy))
    else
      relation.none
    end
  end
end
