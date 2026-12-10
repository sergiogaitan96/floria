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
FactoryBot.define do
  factory :greenhouse, class: "Greenhouse" do
    sequence(:identifier) { |n| "identifier_#{n}" }
    association :farm, factory: :farm
  end
end
