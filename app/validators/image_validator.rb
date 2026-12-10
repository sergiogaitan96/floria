# Active Storage sets content_type from the file's bytes when the file is
# assigned. A file with no recognizable signature keeps the type that its
# upload or filename claims.
class ImageValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    record.errors.add(attribute, :image) if value.attached? && !value.image?
  end
end
