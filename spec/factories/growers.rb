# == Schema Information
#
# Table name: growers
#
#  id         :uuid             not null, primary key
#  name       :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :grower, class: "Grower" do
    name { "name" }
  end
end
