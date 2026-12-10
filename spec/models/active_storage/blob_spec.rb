require "rails_helper"

RSpec.describe ActiveStorage::Blob do
  it "serves a file that a browser or Turbo would run as markup for download" do
    %w[text/html;charset=utf-8 TEXT/HTML text/x-html application/xhtml+xml image/svg+xml text/xml text/htmlé].each do |type|
      blob = described_class.new(content_type: type)

      expect(blob.content_type_for_serving).to eq("application/octet-stream"), type
      expect(blob.forced_disposition_for_serving).to eq(:attachment), type
    end
  end

  it "serves other files with their declared type" do
    expect(described_class.new(content_type: "image/png").content_type_for_serving).to eq("image/png")
  end
end
