require "rails_helper"

RSpec.describe ImageValidator, type: :model do
  subject(:record) { record_class.new }

  let(:record_class) do
    Class.new do
      include ActiveModel::Validations

      def self.name = "Record"

      attr_accessor :upload

      validates :upload, image: true
    end
  end

  it "accepts an attached image and no file" do
    [double("image", attached?: true, image?: true), double("no file", attached?: false)].each do |upload|
      record.upload = upload

      expect(record).to be_valid
    end
  end

  it "rejects an attached file that is not an image" do
    record.upload = double("text file", attached?: true, image?: false)
    record.validate

    expect(record.errors).to be_of_kind(:upload, :image)
  end
end
