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
FactoryBot.define do
  factory :forecast, class: "Forecast" do
    target_week { Date.new(2000, 1, 1, Date::GREGORIAN) }
    stems_p50 { 1 }
    association :crop, factory: :crop
  end
end
