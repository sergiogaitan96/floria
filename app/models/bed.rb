# == Schema Information
#
# Table name: beds
#
#  id            :uuid             not null, primary key
#  area_m2       :decimal(, )
#  identifier    :string           not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  greenhouse_id :uuid             not null
#
# Indexes
#
#  index_beds_on_greenhouse_id_and_identifier  (greenhouse_id,identifier) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (greenhouse_id => greenhouses.id)
#
class Bed < ApplicationRecord
  attr_readonly :greenhouse_id
  belongs_to :greenhouse
  has_many :crops, dependent: :restrict_with_error

  validates :identifier, presence: true
  validates :area_m2, numericality: true, allow_nil: true
  validates :identifier, uniqueness: {scope: :greenhouse_id}
end
