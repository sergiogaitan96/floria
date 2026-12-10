# == Schema Information
#
# Table name: crops
#
#  id              :uuid             not null, primary key
#  ending_date     :date
#  notes           :text
#  planted_area_m2 :decimal(, )
#  planting_date   :date             not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  bed_id          :uuid             not null
#  variety_id      :uuid             not null
#
# Indexes
#
#  index_crops_on_bed_id                (bed_id)
#  index_crops_on_planting_date_and_id  (planting_date,id)
#  index_crops_on_variety_id            (variety_id)
#
# Foreign Keys
#
#  fk_rails_...  (bed_id => beds.id)
#  fk_rails_...  (variety_id => varieties.id)
#
class Crop < ApplicationRecord
  attr_readonly :bed_id
  belongs_to :bed
  belongs_to :variety
  has_many :harvests, dependent: :restrict_with_error
  has_many :forecasts, dependent: :delete_all
  has_many :scans, dependent: :destroy

  scope :newest_planting_first, -> { order(planting_date: :desc, id: :desc) }

  validates :planting_date, presence: true
  validates :planted_area_m2, numericality: true, allow_nil: true
end
