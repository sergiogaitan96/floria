# == Schema Information
#
# Table name: greenhouses
#
#  id         :uuid             not null, primary key
#  identifier :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  farm_id    :uuid             not null
#
# Indexes
#
#  index_greenhouses_on_farm_id_and_identifier  (farm_id,identifier) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (farm_id => farms.id)
#
class Greenhouse < ApplicationRecord
  attr_readonly :farm_id
  belongs_to :farm
  has_many :beds, dependent: :restrict_with_error

  validates :identifier, presence: true
  validates :identifier, uniqueness: {scope: :farm_id}
end
