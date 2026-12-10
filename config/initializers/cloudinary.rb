# Without CLOUDINARY_URL, an upload fails with an unrelated "Must supply api_key" error. Name the missing
# setting when the application first stores a file on Cloudinary instead. Boot, tests on Disk, and
# development seeds, whose placeholders use the local Disk service, do not need it.
ActiveSupport.on_load(:active_storage_blob) do
  before_create { ENV.fetch("CLOUDINARY_URL") if service_name == "cloudinary" }
end
