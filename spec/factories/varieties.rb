# == Schema Information
#
# Table name: varieties
#
#  id          :uuid             not null, primary key
#  color       :string
#  flower_type :string           not null
#  name        :string           not null
#  notes       :text
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  grower_id   :uuid             not null
#
# Indexes
#
#  index_varieties_on_grower_id_and_name  (grower_id,name) UNIQUE
#  index_varieties_on_name_and_id         (name,id)
#
# Foreign Keys
#
#  fk_rails_...  (grower_id => growers.id)
#
FactoryBot.define do
  factory :variety, class: "Variety" do
    sequence(:name) { |n| "name_#{n}" }
    flower_type { "flower_type" }
    association :grower, factory: :grower
  end
end
