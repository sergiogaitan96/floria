module ApplicationHelper
  # Each size is twice the CSS box that scaffold views draw, for high-density screens. Cloudinary resizes images as
  # it delivers them (ActiveStorage::CloudinaryRepresentations), so these variants need no image processor.
  UPLOADED_IMAGE_SIZES = {
    thumbnail: {resize_to_fill: [192, 192]},
    detail: {resize_to_limit: [896, nil]}
  }.freeze

  def full_page_title
    page_title = content_for(:title).presence
    titles = hotwire_native_app? ? [page_title] : [page_title, t("app_name")]

    safe_join(titles.compact.presence || [t("app_name")], " · ")
  end

  # Cloudinary delivers an image that anyone may see from its CDN. Other images link to Active Storage, which checks
  # the record's show_files? Policy rule before redirecting to a link that expires. Formats that Active Storage
  # cannot resize, such as SVG, are delivered as uploaded.
  def uploaded_image_tag(image, size, **options)
    return image_tag(image, **options) unless image.variable?

    variant = image.variant(UPLOADED_IMAGE_SIZES.fetch(size))
    source = if image.blob.service.respond_to?(:public_representation_url) &&
        allowed_to?(:show_files?, image.record, context: {user: nil})
      image.blob.service.public_representation_url(image.blob, variant.variation)
    else
      variant
    end
    image_tag(source, **options)
  end

  # I18n.t, not the t view helper, which would mark a label whose key ends in _html as safe HTML.
  def enum_label(record, attribute)
    I18n.t("enums.#{record.model_name.i18n_key}.#{attribute}.#{record.public_send(attribute)}")
  end
end
