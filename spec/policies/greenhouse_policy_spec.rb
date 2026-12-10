require "rails_helper"
require "action_policy/rspec"

RSpec.describe GreenhousePolicy do
  it "allows manage only for the authorized account" do
    user = create(:user)
    other_user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    record = create(:greenhouse, farm: related_farm)

    expect(described_class.new(record, user: user).apply(:manage?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:manage?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:manage?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:manage?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:manage?)).to be_falsey
    expect(described_class.new(build(:greenhouse, farm: nil), user: user).apply(:manage?)).to be_falsey
  end

  it "allows manage on exactly the records in the manage scope" do
    user = create(:user)
    other_user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user, role: "owner")
    related_farm = create(:farm, grower: related_grower)
    allowed_greenhouse = create(:greenhouse, farm: related_farm)
    admins_only_user = create(:user)
    admins_only_user.update!(admin: true)

    allowed_records = lambda do |account|
      Greenhouse.preload(farm: {grower: :memberships}).select { |greenhouse| described_class.new(greenhouse, user: account).apply(:manage?) }
    end

    expect(allowed_records.call(user)).to include(allowed_greenhouse)
    [user, other_user, admins_only_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Greenhouse.all, type: :active_record_relation, name: :manage)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end

  it "allows read only for the authorized account" do
    user = create(:user)
    other_user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    record = create(:greenhouse, farm: related_farm)

    expect(described_class.new(record, user: user).apply(:read?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:read?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(build(:greenhouse, farm: nil), user: user).apply(:read?)).to be_falsey
  end

  it "allows read on exactly the records in the read scope" do
    user = create(:user)
    other_user = create(:user)
    related_grower = create(:grower)
    create(:membership, grower: related_grower, user: user)
    related_farm = create(:farm, grower: related_grower)
    allowed_greenhouse = create(:greenhouse, farm: related_farm)
    admins_only_user = create(:user)
    admins_only_user.update!(admin: true)

    allowed_records = lambda do |account|
      Greenhouse.preload(farm: {grower: :memberships}).select { |greenhouse| described_class.new(greenhouse, user: account).apply(:read?) }
    end

    expect(allowed_records.call(user)).to include(allowed_greenhouse)
    [user, other_user, admins_only_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Greenhouse.all, type: :active_record_relation, name: :read)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end

  it "uses manage permissions for destroy" do
    policy = described_class.new(user: nil)
    expect(:destroy?).to be_an_alias_of(policy, :manage?)
  end
end
