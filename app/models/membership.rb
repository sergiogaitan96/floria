# == Schema Information
#
# Table name: memberships
#
#  id         :uuid             not null, primary key
#  role       :string           default("staff"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  grower_id  :uuid             not null
#  user_id    :uuid             not null
#
# Indexes
#
#  index_memberships_on_grower_id_and_user_id  (grower_id,user_id) UNIQUE
#  index_memberships_on_user_id_unique         (user_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (grower_id => growers.id)
#  fk_rails_...  (user_id => users.id)
#
class Membership < ApplicationRecord
  # Forms name each User by exact email, and the controller looks it up.
  attr_accessor :user_email

  enum :role,
    {
      "owner" => "owner",
      "staff" => "staff"
    },
    default: "staff",
    validate: true
  validates :role, presence: true

  attr_readonly :grower_id, :user_id
  belongs_to :grower
  belongs_to :user

  # A person belongs to one grower only.
  validates :user, uniqueness: {message: :already_on_a_team}
end
