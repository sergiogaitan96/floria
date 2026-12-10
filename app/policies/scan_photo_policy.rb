class ScanPhotoPolicy < ApplicationPolicy
  def record?
    user&.id.present? && allowed_to?(:read?, record&.scan, with: ScanPolicy)
  end

  def manage?
    user&.id.present? && allowed_to?(:manage?, record&.scan, with: ScanPolicy)
  end

  def read?
    user&.id.present? && allowed_to?(:read?, record&.scan, with: ScanPolicy)
  end

  alias_rule :destroy?, to: :manage?

  # Uploaded files follow the Policies of the pages that show them.
  def show_files?
    (allowed_to?(:read?, record&.scan, with: ScanPolicy) && read?) || read?
  end

  relation_scope(:manage) do |relation|
    if user&.id.present?
      relation.where(scan_id: authorized_scope(Scan.all, as: :manage, with: ScanPolicy))
    else
      relation.none
    end
  end

  relation_scope(:read) do |relation|
    if user&.id.present?
      relation.where(scan_id: authorized_scope(Scan.all, as: :read, with: ScanPolicy))
    else
      relation.none
    end
  end
end
