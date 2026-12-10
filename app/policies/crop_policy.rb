class CropPolicy < ApplicationPolicy
  def manage?
    user&.id.present? && allowed_to?(:manage?, record&.bed, with: BedPolicy)
  end

  def read?
    user&.id.present? && allowed_to?(:read?, record&.bed, with: BedPolicy)
  end

  alias_rule :destroy?, to: :manage?

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(bed_id: authorized_scope(Bed.all, as: :manage, with: BedPolicy))
    else
      relation.none
    end
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(bed_id: authorized_scope(Bed.all, as: :read, with: BedPolicy))
    else
      relation.none
    end
  end
end
