# Week-by-week forecast and harvest totals for a set of crops.
#
# Pass an already authorized Crop relation. A week starts on Monday. For each crop and week, only the most
# recently issued forecast counts, so a revised forecast replaces the earlier one instead of adding to it.
class YieldSummary
  Week = Data.define(:starts_on, :p10, :p50, :p90, :cut, :expected_by_crop) do
    def forecast? = !p50.nil?
  end

  def initialize(crops)
    @crops = crops
  end

  # Every week that has a forecast or a harvest, oldest first, optionally limited to a date range.
  def weeks(within: nil)
    starts = (latest_forecasts.keys.map(&:last) + cut_by_week.keys).uniq.sort
    starts = starts.select { |day| within.cover?(day) } if within
    starts.map { |day| week(day) }
  end

  def week(day)
    starts_on = day.beginning_of_week
    forecasts = latest_forecasts.select { |(_, week_start), _| week_start == starts_on }.values
    Week.new(
      starts_on:,
      p10: forecasts.any? ? forecasts.sum { |forecast| forecast.stems_p10 || forecast.stems_p50 } : nil,
      p50: forecasts.any? ? forecasts.sum(&:stems_p50) : nil,
      p90: forecasts.any? ? forecasts.sum { |forecast| forecast.stems_p90 || forecast.stems_p50 } : nil,
      cut: cut_by_week.fetch(starts_on, 0),
      expected_by_crop: forecasts.to_h { |forecast| [forecast.crop_id, forecast.stems_p50] }
    )
  end

  def expected_through(day)
    latest_forecasts.sum { |(_, week_start), forecast| (week_start <= day.beginning_of_week) ? forecast.stems_p50 : 0 }
  end

  def expected_between(range)
    latest_forecasts.sum { |(_, week_start), forecast| range.cover?(week_start) ? forecast.stems_p50 : 0 }
  end

  def cut_total = harvest_rows.sum { |row| row[:stems] }

  def cut_through(day) = harvest_rows.sum { |row| (row[:harvest_date] <= day.end_of_week) ? row[:stems] : 0 }

  def premium_share
    total = cut_total
    return nil if total.zero?

    harvest_rows.sum { |row| (row[:grade] == "premium") ? row[:stems] : 0 }.fdiv(total)
  end

  # The largest stem count any week shows, for scaling bars.
  def scale_for(weeks)
    [weeks.map { |week| [week.p90, week.cut].compact.max }.compact.max.to_i, 1].max
  end

  private

  attr_reader :crops

  def latest_forecasts
    @latest_forecasts ||= Forecast.where(crop_id: crops.select(:id))
      .order(:issued_on, :id)
      .each_with_object({}) { |forecast, latest| latest[[forecast.crop_id, forecast.target_week.beginning_of_week]] = forecast }
  end

  def harvest_rows
    @harvest_rows ||= Harvest.where(crop_id: crops.select(:id)).pluck(:harvest_date, :stems, :grade)
      .map { |harvest_date, stems, grade| {harvest_date:, stems:, grade:} }
  end

  def cut_by_week
    @cut_by_week ||= harvest_rows.group_by { |row| row[:harvest_date].beginning_of_week }
      .transform_values { |rows| rows.sum { |row| row[:stems] } }
  end
end
