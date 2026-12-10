# == Schema Information
#
# Table name: harvests
#
#  id             :uuid             not null, primary key
#  grade          :string           default("standard"), not null
#  harvest_date   :date             not null
#  notes          :text
#  stems          :integer          not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  crop_id        :uuid             not null
#  recorded_by_id :uuid
#
# Indexes
#
#  index_harvests_on_crop_id              (crop_id)
#  index_harvests_on_harvest_date_and_id  (harvest_date,id)
#  index_harvests_on_recorded_by_id       (recorded_by_id)
#
# Foreign Keys
#
#  fk_rails_...  (crop_id => crops.id)
#  fk_rails_...  (recorded_by_id => users.id)
#
class Harvest < ApplicationRecord
  attribute :harvest_date, default: -> { Date.current }

  enum :grade,
    {
      "premium" => "premium",
      "standard" => "standard",
      "seconds" => "seconds"
    },
    default: "standard",
    validate: true
  validates :grade, presence: true

  attr_readonly :crop_id
  belongs_to :crop
  belongs_to :recorded_by, class_name: "User", optional: true

  scope :newest_first, -> { order(harvest_date: :desc, id: :desc) }

  validates :harvest_date, presence: true
  validates :stems, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}
end
