# == Schema Information
#
# Table name: growers
#
#  id         :uuid             not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Grower < ApplicationRecord
  has_many :farms, dependent: :restrict_with_error
  has_many :varieties, dependent: :restrict_with_error
  has_many :memberships, dependent: :delete_all

  validates :name, presence: true
end
