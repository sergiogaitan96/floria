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
FactoryBot.define do
  factory :harvest, class: "Harvest" do
    stems { 1 }
    association :crop, factory: :crop
  end
end
