# == Schema Information
#
# Table name: users
#
#  id             :uuid             not null, primary key
#  account_status :integer          default(2), not null
#  admin          :boolean          default(FALSE), not null
#  email          :string(254)      not null
#  language       :string           default("en"), not null
#  name           :string           not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
# Indexes
#
#  users_email_unique  (email) UNIQUE
#
FactoryBot.define do
  factory :user, class: "User" do
    name { "name" }
    sequence(:email) { |n| "person#{n}@example.com" }
    password { "a sufficiently long password" }
    account_status { 2 }
  end
end
