# == Schema Information
#
# Table name: farms
#
#  id         :uuid             not null, primary key
#  lat        :decimal(, )
#  location   :string
#  lon        :decimal(, )
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  grower_id  :uuid             not null
#
# Indexes
#
#  index_farms_on_grower_id  (grower_id)
#
# Foreign Keys
#
#  fk_rails_...  (grower_id => growers.id)
#
class Farm < ApplicationRecord
  attr_readonly :grower_id
  belongs_to :grower
  has_many :greenhouses, dependent: :restrict_with_error

  validates :name, presence: true
  validates :lat, numericality: true, allow_nil: true
  validates :lon, numericality: true, allow_nil: true
end
