require "rails_helper"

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
RSpec.describe Membership, type: :model do
  subject { build(:membership) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires role" do
    is_expected.to validate_presence_of(:role)
  end

  it "requires grower" do
    record = build(:membership, grower: nil)
    record.validate

    expect(record.errors[:grower]).not_to be_empty
  end

  it "requires user" do
    record = build(:membership, user: nil)
    record.validate

    expect(record.errors[:user]).not_to be_empty
  end

  # Changed from "unique per grower": a person belongs to one grower only (decided Dec 10, 2026).
  it "allows a person on one grower's team only" do
    existing = create(:membership)

    expect(existing).to validate_uniqueness_of(:user).with_message(:already_on_a_team)
    other_grower = build(:membership, user: existing.user)
    expect(other_grower).not_to be_valid
    expect(other_grower.errors[:user]).to include("is already on a grower's team")
  end
end
