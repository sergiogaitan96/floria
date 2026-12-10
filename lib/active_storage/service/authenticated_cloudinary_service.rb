require "active_storage/service/cloudinary_service"

module ActiveStorage
  # Stores uploads as Cloudinary "authenticated" assets, which no unsigned URL can fetch. Like Rails' private S3
  # service, it returns links that expire after ActiveStorage.service_urls_expire_in.
  #
  # The links use Cloudinary's download API. Its Ruby SDK does not send the REST API's transformation parameter,
  # so this service signs it to deliver resized representations without Active Storage variant processing.
  class Service::AuthenticatedCloudinaryService < Service::CloudinaryService
    CROPS = {resize_to_limit: "limit", resize_to_fill: "fill", resize_to_fit: "fit"}.freeze

    def url(key, expires_in: ActiveStorage.service_urls_expire_in, filename: nil, content_type: "", disposition: nil,
      transformation: nil, format: nil, **)
      key = find_blob_or_use_key(key)
      instrument :url, key: key do |payload|
        params = Cloudinary::Utils.sign_request({
          timestamp: Time.now.to_i,
          public_id: public_id(key, filename, content_type),
          format: format || ext_for_file(key, filename, content_type),
          type: "authenticated",
          expires_at: expires_in.from_now.to_i,
          attachment: disposition.to_s == "attachment" || nil,
          transformation:
        }.compact)
        # Rails passes the serving type, such as application/octet-stream for SVG; Cloudinary needs the stored one.
        api_url = Cloudinary::Utils.cloudinary_api_url("download", resource_type: resource_type(nil, key))

        payload[:url] = "#{api_url}?#{params.to_query}"
      end
    end

    def representation_url(blob, variation, **)
      url(blob.key, filename: blob.filename, content_type: blob.content_type, format: variation.format,
        transformation: Cloudinary::Utils.generate_transformation_string(resize(variation)), **)
    end

    # A permanent, signed CDN link with automatic format and quality, for images that anyone may see.
    def public_representation_url(blob, variation)
      Cloudinary::Utils.cloudinary_url(public_id(blob.key), type: "authenticated", sign_url: true, secure: true,
        resource_type: resource_type(nil, blob.key), transformation: [resize(variation), {fetch_format: "auto", quality: "auto"}])
    end

    private

    def resize(variation)
      crop, (width, height) = variation.transformations.except(:format).sole
      {crop: CROPS.fetch(crop), width:, height:}.compact
    end
  end
end
