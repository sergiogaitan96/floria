require "rails_helper"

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
RSpec.describe User, type: :model do
  subject { build(:user) }

  it "is valid with the required data" do
    is_expected.to be_valid
  end

  it "requires name" do
    is_expected.to validate_presence_of(:name)
  end

  it "requires language" do
    is_expected.to validate_presence_of(:language)
  end

  it "requires admin" do
    is_expected.not_to allow_value(nil).for(:admin)
  end

  it "accepts false for admin" do
    is_expected.to allow_value(false).for(:admin)
  end

  it "deletes Membership records linked by user" do
    record = create(:user)
    referencing_record = create(:membership, user: record)
    retained_grower = referencing_record.grower

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(Membership.exists?(referencing_record.id)).to be(false)
    expect(Grower.exists?(retained_grower.id)).to be(true)
  end

  it "clears Harvest.recorded_by while retaining the record" do
    record = create(:user)
    referencing_record = create(:harvest, recorded_by: record)

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(referencing_record.reload.recorded_by_id).to be_nil
  end

  it "clears Scan.captured_by while retaining the record" do
    record = create(:user)
    referencing_record = create(:scan, captured_by: record)

    record.destroy!

    expect(described_class.exists?(record.id)).to be(false)
    expect(referencing_record.reload.captured_by_id).to be_nil
  end
end
