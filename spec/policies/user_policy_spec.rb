require "rails_helper"

RSpec.describe UserPolicy do
  it "allows administer only where its condition holds" do
    user = create(:user)
    record = create(:user, admin: true)

    expect(described_class.new(record, user: user).apply(:administer?)).to be_truthy
    expect(described_class.new(nil, user: user).apply(:administer?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:administer?)).to be_falsey

    denied_record = create(:user, admin: false)
    expect(described_class.new(denied_record, user: user).apply(:administer?)).to be_falsey
  end

  it "allows update only for the authorized account" do
    user = create(:user)
    other_user = create(:user)
    record = User.find(user.id)

    expect(described_class.new(record, user: user).apply(:update?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:update?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:update?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:update?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:update?)).to be_falsey
  end

  it "allows read only for the authorized account" do
    user = create(:user)
    other_user = create(:user)
    record = User.find(user.id)

    expect(described_class.new(record, user: user).apply(:read?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:read?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:read?)).to be_falsey
  end

  it "allows use_app only for the authorized account" do
    user = create(:user)
    other_user = create(:user)
    record = User.find(user.id)

    expect(described_class.new(record, user: user).apply(:use_app?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:use_app?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:use_app?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:use_app?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:use_app?)).to be_falsey
  end

  it "allows use_app on exactly the records in the use_app scope" do
    user = create(:user)
    other_user = create(:user)
    allowed_user = User.find(user.id)
    other_user = User.find(other_user.id)

    allowed_records = lambda do |account|
      User.all.select { |user_record| described_class.new(user_record, user: account).apply(:use_app?) }
    end

    expect(allowed_records.call(user)).to include(allowed_user)
    expect(allowed_records.call(user)).not_to include(other_user)
    [user, other_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(User.all, type: :active_record_relation, name: :use_app)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end
end
