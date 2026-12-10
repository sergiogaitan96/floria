require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  subject(:document) { Nokogiri::HTML.fragment(helper.render(inline: "<title><%= full_page_title %></title>")) }

  [false, true].each do |native_request|
    context "with a #{native_request ? "native" : "browser"} request" do
      before { allow(helper).to receive(:hotwire_native_app?).and_return(native_request) }

      it "uses the application name when the page has no title" do
        expect(document.at_css("title").text).to eq(I18n.t("app_name"))
      end

      it "uses the application name when the page title is blank" do
        helper.content_for :title, " "

        expect(document.at_css("title").text).to eq(I18n.t("app_name"))
      end

      it "escapes page text exactly once without inserting markup" do
        page_title = %(Joe's "R&D" </title><script id="title-payload">alert(1)</script>)
        helper.content_for :title, page_title
        expected_title = native_request ? page_title : "#{page_title} · #{I18n.t("app_name")}"

        expect(document.css("title").map(&:text)).to eq([expected_title])
        expect(document.css("script#title-payload")).to be_empty
      end
    end
  end

  describe "#uploaded_image_tag" do
    def image_source(image, size)
      Nokogiri::HTML.fragment(helper.uploaded_image_tag(image, size, alt: "Upload")).at_css("img")["src"]
    end

    it "links each size of an image on local disk to an Active Storage representation" do
      blob = ActiveStorage::Blob.create_and_upload!(
        io: file_fixture("firstdraft-image.png").open, filename: "firstdraft-image.png"
      )
      image = ActiveStorage::Attachment.new(blob:)

      expect(image_source(image, :thumbnail)).to eq(helper.polymorphic_url(image.variant(resize_to_fill: [192, 192])))
      expect(image_source(image, :detail)).to eq(helper.polymorphic_url(image.variant(resize_to_limit: [896, nil])))
    end

    it "links an image that Active Storage cannot resize to the file as uploaded" do
      blob = ActiveStorage::Blob.create_and_upload!(
        io: StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'/>"), filename: "logo.svg",
        content_type: "image/svg+xml", identify: false
      )
      image = ActiveStorage::Attachment.new(blob:)

      expect(image_source(image, :thumbnail)).to eq(helper.polymorphic_url(image))
    end

    context "with an image stored on Cloudinary" do
      around do |example|
        config = Cloudinary.config.to_h.slice(:cloud_name, :api_key, :api_secret)
        Cloudinary.config(cloud_name: "demo", api_key: "1234", api_secret: "secret")
        example.run
      ensure
        Cloudinary.config(config)
      end

      let(:image) do
        # insert! skips the callback that requires CLOUDINARY_URL before a real upload.
        id = ActiveStorage::Blob.insert!(
          {key: "upload", filename: "upload.jpg", content_type: "image/jpeg", service_name: "cloudinary", byte_size: 1}
        ).first["id"]
        ActiveStorage::Attachment.new(blob: ActiveStorage::Blob.find(id))
      end

      it "asks Cloudinary's CDN for an image that anyone may see" do
        allow(helper).to receive(:allowed_to?).with(:show_files?, nil, context: {user: nil}).and_return(true)

        expect(image_source(image, :thumbnail))
          .to match(%r{/demo/image/authenticated/s--[\w-]{8}--/c_fill,h_192,w_192/f_auto,q_auto/upload})
      end

      it "links a protected image to an Active Storage representation" do
        allow(helper).to receive(:allowed_to?).with(:show_files?, nil, context: {user: nil}).and_return(false)

        expect(image_source(image, :detail)).to include("/rails/active_storage/representations/redirect/")
      end
    end
  end

  describe "#enum_label" do
    it "reads the label from the enum's translations" do
      record = Membership.new(role: "owner")

      expect(helper.enum_label(record, :role)).to eq("Owner")
    end
  end
end
