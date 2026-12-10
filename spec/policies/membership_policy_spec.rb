require "rails_helper"

RSpec.describe MembershipPolicy do
  it "allows read only for the authorized account" do
    user = create(:user)
    other_user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    record = create(:membership, grower: related_grower)

    expect(described_class.new(record, user: user).apply(:read?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:read?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(build(:membership, grower: nil), user: user).apply(:read?)).to be_falsey
  end

  it "allows read on exactly the records in the read scope" do
    user = create(:user)
    other_user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    allowed_membership = create(:membership, grower: related_grower)
    admins_only_user = create(:user)
    admins_only_user.update!(admin: true)

    allowed_records = lambda do |account|
      Membership.preload(grower: :memberships).select { |membership| described_class.new(membership, user: account).apply(:read?) }
    end

    expect(allowed_records.call(user)).to include(allowed_membership)
    [user, other_user, admins_only_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Membership.all, type: :active_record_relation, name: :read)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end
end
