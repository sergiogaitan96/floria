# Cloudinary resizes images as it delivers them, so a representation of a Cloudinary file redirects to a resized
# link instead of processing an Active Storage variant. config/initializers/active_storage.rb prepends this to
# Active Storage's representation redirect controller.
module ActiveStorage::CloudinaryRepresentations
  def show
    return super unless @variation

    expires_in ActiveStorage.service_urls_expire_in
    redirect_to @blob.service.representation_url(@blob, @variation, disposition: params[:disposition]),
      allow_other_host: true
  end

  private

  def set_representation
    return super unless @blob.service.respond_to?(:representation_url)

    @variation = ActiveStorage::Variation.wrap(params[:variation_key])
  rescue ActiveSupport::MessageVerifier::InvalidSignature
    head :not_found
  end
end
