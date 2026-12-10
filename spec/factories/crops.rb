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
FactoryBot.define do
  factory :crop, class: "Crop" do
    planting_date { Date.new(2000, 1, 1, Date::GREGORIAN) }
    association :bed, factory: :bed
    association :variety, factory: :variety
  end
end
