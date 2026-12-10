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
FactoryBot.define do
  factory :bed, class: "Bed" do
    sequence(:identifier) { |n| "identifier_#{n}" }
    association :greenhouse, factory: :greenhouse
  end
end
