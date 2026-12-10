# Active Storage's controllers serve any file whose signed ID a requester holds. config/initializers/active_storage.rb
# includes this concern into them, so a file is served only to someone allowed by the show_files? rule of its
# record's Policy, which allows whoever can open a page that shows the file.
module ActiveStorage::Authorization
  extend ActiveSupport::Concern

  included do
    authorize :user, through: :current_account
    before_action :authorize_file_access

    # Representations process their variant in a before_action, which must wait for the Policy.
    if private_method_defined?(:set_representation)
      skip_before_action :set_representation
      before_action :set_representation
    end
  end

  private

  def current_account
    rodauth.rails_account if rodauth.logged_in?
  end

  def authorize_file_access
    return if file_owners(@blob).any? { |owner| allowed_to?(:show_files?, owner) }

    # A file path's extension sets request.format, so ask what the browser accepts: a page or an image.
    if current_account.nil? && request.accepts.first&.html?
      rodauth.require_account
    else
      head :forbidden
    end
  end

  # Variant and preview images belong to the file they were made from. A file no record owns is shown to no one.
  def file_owners(blob)
    blob.attachments.flat_map do |attachment|
      case attachment.record
      in ActiveStorage::VariantRecord => variant_record then file_owners(variant_record.blob)
      in ActiveStorage::Blob => original then file_owners(original)
      in record then [record]
      end
    end
  end

  # Rails' proxy controllers mark every file publicly cacheable; a shared cache must not keep a protected one.
  def http_cache_forever(public: false, &) = super(public: false, &)
end
