require "rails_helper"

RSpec.describe GrowerPolicy do
  it "allows read only for the authorized account" do
    user = create(:user)
    other_user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user)

    expect(described_class.new(record, user: user).apply(:read?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:read?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:read?)).to be_falsey
  end

  it "allows read on any record for an account that user.admins_only allows" do
    user = create(:user)
    other_user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: other_user)
    user.update!(admin: true)

    expect(described_class.new(record, user: user).apply(:read?)).to be_truthy
    expect(described_class.new(nil, user: user).apply(:read?)).to be_falsey
  end

  it "allows read on exactly the records in the read scope" do
    user = create(:user)
    other_user = create(:user)
    allowed_grower = create(:grower)
    create(:membership, grower: allowed_grower, user: user)
    other_grower = create(:grower)
    create(:membership, grower: other_grower, user: other_user)
    admins_only_user = create(:user)
    admins_only_user.update!(admin: true)

    allowed_records = lambda do |account|
      Grower.preload(:memberships).select { |grower| described_class.new(grower, user: account).apply(:read?) }
    end

    expect(allowed_records.call(user)).to include(allowed_grower)
    expect(allowed_records.call(user)).not_to include(other_grower)
    expect(allowed_records.call(admins_only_user)).to include(allowed_grower, other_grower)
    [user, other_user, admins_only_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Grower.all, type: :active_record_relation, name: :read)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end

  it "allows manage only for the authorized account" do
    user = create(:user)
    other_user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: user, role: "owner")

    expect(described_class.new(record, user: user).apply(:manage?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:manage?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:manage?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:manage?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:manage?)).to be_falsey
  end

  it "allows manage on any record for an account that user.admins_only allows" do
    user = create(:user)
    other_user = create(:user)
    record = create(:grower)
    create(:membership, grower: record, user: other_user, role: "owner")
    user.update!(admin: true)

    expect(described_class.new(record, user: user).apply(:manage?)).to be_truthy
    expect(described_class.new(nil, user: user).apply(:manage?)).to be_falsey
  end

  it "allows manage on exactly the records in the manage scope" do
    user = create(:user)
    other_user = create(:user)
    allowed_grower = create(:grower)
    create(:membership, grower: allowed_grower, user: user, role: "owner")
    other_grower = create(:grower)
    create(:membership, grower: other_grower, user: other_user, role: "owner")
    admins_only_user = create(:user)
    admins_only_user.update!(admin: true)

    allowed_records = lambda do |account|
      Grower.preload(:memberships).select { |grower| described_class.new(grower, user: account).apply(:manage?) }
    end

    expect(allowed_records.call(user)).to include(allowed_grower)
    expect(allowed_records.call(user)).not_to include(other_grower)
    expect(allowed_records.call(admins_only_user)).to include(allowed_grower, other_grower)
    [user, other_user, admins_only_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Grower.all, type: :active_record_relation, name: :manage)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end
end
