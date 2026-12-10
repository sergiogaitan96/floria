require "rails_helper"

RSpec.describe "Translations" do
  def flat(hash, prefix = nil)
    hash.each_with_object({}) do |(key, value), keys|
      path = [prefix, key].compact.join(".")
      value.is_a?(Hash) ? keys.merge!(flat(value, path)) : keys[path] = value
    end
  end

  def keys_for(locale)
    Rails.root.glob("config/locales/*.yml").sum([]) do |file|
      tree = YAML.load_file(file)[locale.to_s]
      tree ? flat(tree).keys : []
    end.to_set
  end

  def translations_for(locale)
    Rails.root.glob("config/locales/*.yml").each_with_object({}) do |file, all|
      all.merge!(flat(YAML.load_file(file)[locale.to_s] || {}))
    end
  end

  it "has a Spanish translation for every English key except the draft legal pages" do
    english = keys_for(:en).reject { |key| key.start_with?("pages.") }

    expect(english.to_set - keys_for(:es)).to be_empty
  end

  it "keeps the same interpolation names in Spanish" do
    english = translations_for(:en)
    spanish = translations_for(:es)

    mismatched = spanish.filter_map do |key, value|
      source = english[key]
      next unless source.is_a?(String) && value.is_a?(String)

      key if source.scan(/%\{\w+\}/).sort != value.scan(/%\{\w+\}/).sort
    end
    expect(mismatched).to be_empty
  end

  it "shows Spanish dates, numbers, and validation messages" do
    I18n.with_locale(:es) do
      expect(I18n.l(Date.new(2026, 9, 15), format: :long)).to eq("15 de septiembre de 2026")
      expect(ActiveSupport::NumberHelper.number_to_delimited(1400)).to eq("1.400")
      expect(Grower.new.tap(&:validate).errors.full_messages).to include("Nombre no puede estar en blanco")
    end
  end
end
