# app/helpers/date_filter_helper.rb
module DateFilterHelper
  def date_filter_presets
    today = Date.current
    {
      "today"      => { label: "Leo",           from: today,                          to: today },
      "week"       => { label: "Wiki",           from: today.beginning_of_week,        to: today.end_of_week },
      "month"      => { label: "Mwezi",          from: today.beginning_of_month,       to: today.end_of_month },
      "q1"         => { label: "Q1",             from: Date.new(today.year, 1, 1),     to: Date.new(today.year, 3, 31) },
      "q2"         => { label: "Q2",             from: Date.new(today.year, 4, 1),     to: Date.new(today.year, 6, 30) },
      "q3"         => { label: "Q3",             from: Date.new(today.year, 7, 1),     to: Date.new(today.year, 9, 30) },
      "q4"         => { label: "Q4",             from: Date.new(today.year, 10, 1),    to: Date.new(today.year, 12, 31) },
      "year"       => { label: "Mwaka",          from: today.beginning_of_year,        to: today.end_of_year }
    }
  end

  # Resolve params → { from:, to:, period: }
  def resolve_date_filter(params)
    # 1. Specific month + year (kama params[:month] ipo)
    if params[:month].present?
      year  = (params[:year].presence || Date.current.year).to_i
      month = params[:month].to_i
      return { from: Date.new(year, month, 1), to: Date.new(year, month, -1), period: "specific_month" }
    end

    # 2. Preset (today, week, month, q1–q4, year)
    if params[:period].present?
      preset = date_filter_presets[params[:period]]
      if preset
        # Kwa Q1–Q4 na year, tumia params[:year] kama ipo
        if %w[q1 q2 q3 q4 year].include?(params[:period]) && params[:year].present?
          year = params[:year].to_i
          q = {
            "q1"   => { from: Date.new(year, 1, 1),  to: Date.new(year, 3, 31) },
            "q2"   => { from: Date.new(year, 4, 1),  to: Date.new(year, 6, 30) },
            "q3"   => { from: Date.new(year, 7, 1),  to: Date.new(year, 9, 30) },
            "q4"   => { from: Date.new(year, 10, 1), to: Date.new(year, 12, 31) },
            "year" => { from: Date.new(year, 1, 1),  to: Date.new(year, 12, 31) }
          }[params[:period]]
          return { from: q[:from], to: q[:to], period: params[:period] }
        end
        return { from: preset[:from], to: preset[:to], period: params[:period] }
      end
    end

    # 3. Explicit from/to
    if params[:from].present? && params[:to].present?
      return { from: Date.parse(params[:from]), to: Date.parse(params[:to]), period: "custom" }
    end

    # 4. Default: leo
    today = Date.current
    { from: today, to: today, period: "today" }
  end
end