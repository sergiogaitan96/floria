class MembershipPolicy < ApplicationPolicy
  def read?
    user&.id.present? && allowed_to?(:read?, record&.grower, with: GrowerPolicy)
  end

  # An owner removes field staff from their own grower's team; nobody removes themselves this way.
  def remove?
    user&.id.present? && record.present? && record.staff? && record.user_id != user.id &&
      allowed_to?(:manage?, record.grower, with: GrowerPolicy)
  end

  relation_scope(:remove) do |relation|
    if user&.id.present?
      relation.where(role: "staff").where.not(user_id: user.id)
        .where(grower_id: authorized_scope(Grower.all, as: :manage, with: GrowerPolicy))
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
