# Uploaded files follow the Policies of the pages that show them; see ActiveStorage::Authorization.
Rails.application.config.to_prepare do
  [
    ActiveStorage::Blobs::RedirectController,
    ActiveStorage::Blobs::ProxyController,
    ActiveStorage::Representations::RedirectController,
    ActiveStorage::Representations::ProxyController
  ].each { |controller| controller.include ActiveStorage::Authorization }
  ActiveStorage::Representations::RedirectController.prepend ActiveStorage::CloudinaryRepresentations

  # Generated forms send files with their record, so nothing uploads directly from the browser.
  ActiveStorage::DirectUploadsController.before_action { head :forbidden }
end

# Active Storage attaches a file given its signed ID, which every file URL contains, so a copied URL could attach
# someone's file to another record. A file belongs to the first record that attaches it.
ActiveSupport.on_load(:active_storage_attachment) do
  validates :blob_id, uniqueness: true, on: :create
end

# Turbo renders any response whose type it reads as HTML, whatever its Content-Disposition, and browsers run
# scripts in SVG and XML. Rails forces only exact types such as "text/html" to download, so a file declared as
# "text/html;charset=utf-8", another HTML variant, or a non-ASCII type would otherwise render on this origin.
ActiveSupport.on_load(:active_storage_blob) do
  def forcibly_serve_as_binary?
    declared = content_type.to_s.strip
    super || !declared.ascii_only? ||
      %r{\A(?:text/(?:[^\s;,]+\b)?html|application/xhtml\+xml|image/svg\+xml|application/xml|text/xml)\b}i.match?(declared)
  end
end
