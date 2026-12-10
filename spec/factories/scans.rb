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
FactoryBot.define do
  factory :scan, class: "Scan" do
    association :crop, factory: :crop
  end
end
