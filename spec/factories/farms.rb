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
FactoryBot.define do
  factory :farm, class: "Farm" do
    name { "name" }
    association :grower, factory: :grower
  end
end
