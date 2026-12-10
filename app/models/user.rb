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
class User < ApplicationRecord
  include Rodauth::Rails.model(association_options: {dependent: nil})

  enum :language,
    {
      "en" => "en",
      "es" => "es"
    },
    default: "en",
    validate: true
  validates :language, presence: true

  has_many :memberships, dependent: :delete_all
  has_many :recorded_harvests, class_name: "Harvest", foreign_key: "recorded_by_id", dependent: :nullify
  has_many :captured_scans, class_name: "Scan", foreign_key: "captured_by_id", dependent: :nullify

  validates :name, presence: true

  # Each person belongs to one grower's team (memberships.user_id is unique).
  def membership = memberships.first

  def grower = membership&.grower

  def grower_owner? = membership&.owner? || false
  validates :admin, inclusion: {in: [true, false]}
end
