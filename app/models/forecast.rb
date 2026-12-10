# == Schema Information
#
# Table name: forecasts
#
#  id            :uuid             not null, primary key
#  issued_on     :date             not null
#  model_version :string
#  stems_p10     :integer
#  stems_p50     :integer          not null
#  stems_p90     :integer
#  target_week   :date             not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  crop_id       :uuid             not null
#
# Indexes
#
#  index_forecasts_on_crop_id             (crop_id)
#  index_forecasts_on_target_week_and_id  (target_week,id)
#
# Foreign Keys
#
#  fk_rails_...  (crop_id => crops.id)
#
class Forecast < ApplicationRecord
  attribute :issued_on, default: -> { Date.current }

  attr_readonly :crop_id
  belongs_to :crop

  scope :by_target_week, -> { order(target_week: :asc, id: :asc) }

  validates :target_week, presence: true
  validates :issued_on, presence: true
  validates :stems_p10, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
  validates :stems_p50, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}
  validates :stems_p90, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true
end
