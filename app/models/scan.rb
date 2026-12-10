# == Schema Information
#
# Table name: scans
#
#  id                 :uuid             not null, primary key
#  captured_at        :datetime         not null
#  model_version      :string
#  notes              :text
#  source             :string           default("phone"), not null
#  stage_counts       :jsonb
#  status             :string           default("uploaded"), not null
#  stems_ready_to_cut :integer
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  captured_by_id     :uuid
#  crop_id            :uuid             not null
#
# Indexes
#
#  index_scans_on_captured_at_and_id  (captured_at,id)
#  index_scans_on_captured_by_id      (captured_by_id)
#  index_scans_on_crop_id             (crop_id)
#
# Foreign Keys
#
#  fk_rails_...  (captured_by_id => users.id)
#  fk_rails_...  (crop_id => crops.id)
#
class Scan < ApplicationRecord
  attribute :captured_at, default: -> { Time.current }

  enum :source,
    {
      "phone" => "phone",
      "tablet" => "tablet",
      "drone" => "drone",
      "fixed_camera" => "fixed_camera"
    },
    default: "phone",
    validate: true
  validates :source, presence: true
  enum :status,
    {
      "uploaded" => "uploaded",
      "processing" => "processing",
      "processed" => "processed",
      "failed" => "failed"
    },
    default: "uploaded",
    validate: true
  validates :status, presence: true

  attr_readonly :crop_id
  belongs_to :crop
  belongs_to :captured_by, class_name: "User", optional: true
  has_many :photos, class_name: "ScanPhoto", dependent: :destroy

  scope :newest_first, -> { order(captured_at: :desc, id: :desc) }

  validates :captured_at, presence: true
  validates :stems_ready_to_cut, numericality: {only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2147483647}, allow_nil: true

  validate { errors.add(:stage_counts, :invalid) if @stage_counts_unparsable }
  validate :stage_counts_are_counts_per_stage, unless: -> { @stage_counts_unparsable }

  def stage_counts=(value)
    @stage_counts_unparsable = false
    super(value.is_a?(String) ? (JSON.parse(value) if value.present?) : value)
  rescue JSON::ParserError
    @stage_counts_unparsable = true
    super
  end

  # The vision model writes one whole, non-negative count per bloom stage, keyed by a
  # snake_case stage name, such as {"tight_bud" => 420, "color_showing" => 260}.
  STAGE_NAME = /\A[a-z][a-z0-9_]*\z/

  # Known stages from bud to open bloom; any other stage the model reports follows them, by name.
  STAGE_ORDER = %w[tight_bud color_showing open].freeze

  # Every stage's count from bud to bloom; empty when not analyzed. PostgreSQL's jsonb does not keep key order.
  def stage_count_pairs
    return [] unless stage_counts.is_a?(Hash)

    stage_counts.to_a.sort_by { |stage, _| [STAGE_ORDER.index(stage.to_s) || STAGE_ORDER.size, stage.to_s] }
  end

  private

  def stage_counts_are_counts_per_stage
    return if stage_counts.nil?

    valid = stage_counts.is_a?(Hash) && stage_counts.any? &&
      stage_counts.all? { |stage, count| stage.to_s.match?(STAGE_NAME) && count.is_a?(Integer) && count >= 0 }
    errors.add(:stage_counts, :counts_per_stage) unless valid
  end
end
