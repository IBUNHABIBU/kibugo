# app/helpers/date_filter_helper.rb
module DateFilterHelper
  # Presets za filters
  # Returns { label:, from:, to: }
  def date_filter_presets
    today = Date.current
    {
      "today"      => { label: "Leo",           from: today,                          to: today },
      "week"       => { label: "Wiki hii",       from: today.beginning_of_week,        to: today.end_of_week },
      "month"      => { label: "Mwezi huu",      from: today.beginning_of_month,       to: today.end_of_month },
      "last_month" => { label: "Mwezi uliopita", from: today.prev_month.beginning_of_month, to: today.prev_month.end_of_month },
      "quarter"    => { label: "Robo hii (Q#{today.quarter})", from: today.beginning_of_quarter, to: today.end_of_quarter },
      "year"       => { label: "Mwaka huu",      from: today.beginning_of_year,        to: today.end_of_year }
    }
  end

  # Presets za robo (Q1–Q4) kwa mwaka wowote
  # Returns { label:, from:, to: }
  def quarter_presets(year: Date.current.year)
    {
      "q1" => { label: "Q1 #{year}", from: Date.new(year, 1, 1),  to: Date.new(year, 3, 31) },
      "q2" => { label: "Q2 #{year}", from: Date.new(year, 4, 1),  to: Date.new(year, 6, 30) },
      "q3" => { label: "Q3 #{year}", from: Date.new(year, 7, 1),  to: Date.new(year, 9, 30) },
      "q4" => { label: "Q4 #{year}", from: Date.new(year, 10, 1), to: Date.new(year, 12, 31) }
    }
  end

  # Presets za miezi (Jan–Dec) kwa mwaka wowote
  def month_presets(year: Date.current.year)
    Date::MONTHNAMES[1..12].each_with_index.map do |name, i|
      month = i + 1
      {
        key: "month_#{month}",
        label: "#{name} #{year}",
        from: Date.new(year, month, 1),
        to: Date.new(year, month, -1) # siku ya mwisho ya mwezi
      }
    end
  end

  # Resolve filter params → { from:, to: }
  def resolve_date_filter(params)
    # Kama kuna from/to explicit, tumia
    if params[:from].present? && params[:to].present?
      return { from: Date.parse(params[:from]), to: Date.parse(params[:to]) }
    end

    # Kama kuna preset, tumia
    if params[:preset].present?
      preset = date_filter_presets[params[:preset]]
      return { from: preset[:from], to: preset[:to] } if preset
    end

    # Kama kuna quarter
    if params[:quarter].present?
      year = (params[:year].presence || Date.current.year).to_i
      quarter = quarter_presets(year: year)[params[:quarter]]
      return { from: quarter[:from], to: quarter[:to] } if quarter
    end

    # Kama kuna month
    if params[:month].present?
      year = (params[:year].presence || Date.current.year).to_i
      month = params[:month].to_i
      return { from: Date.new(year, month, 1), to: Date.new(year, month, -1) }
    end

    # Default: mwezi huu
    { from: Date.current.beginning_of_month, to: Date.current.end_of_month }
  end
end