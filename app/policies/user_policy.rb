class UserPolicy < ApplicationPolicy
  def administer?
    record&.admin == true
  end

  def update?
    user&.id.present? && record == user
  end

  def read?
    user&.id.present? && record == user
  end

  def use_app?
    user&.id.present? && record == user
  end

  relation_scope(:use_app) do |relation|
    if user&.id.present?
      relation.where(id: user.id)
    else
      relation.none
    end
  end
end
