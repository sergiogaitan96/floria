class GrowerPolicy < ApplicationPolicy
  def read?
    user&.id.present? &&
      record.present? &&
      (record.memberships.any? { |membership| membership.user_id == user.id } || allowed_to?(:administer?, user, with: UserPolicy))
  end

  def manage?
    user&.id.present? &&
      record.present? &&
      (record.memberships.any? { |membership| membership.user_id == user.id && membership.role == "owner" } || allowed_to?(:administer?, user, with: UserPolicy))
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(id: Membership.where(user_id: user.id).select(:grower_id))
        .or(allowed_to?(:administer?, user, with: UserPolicy) ? relation : relation.none)
    else
      relation.none
    end
  end

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(id: Membership.where(user_id: user.id, role: "owner").select(:grower_id))
        .or(allowed_to?(:administer?, user, with: UserPolicy) ? relation : relation.none)
    else
      relation.none
    end
  end
end
