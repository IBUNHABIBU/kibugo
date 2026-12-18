# app/helpers/button_helper.rb
module ButtonHelper
  # Variants: :primary, :secondary, :danger, :ghost, :emerald
  # Sizes: :sm, :md, :lg
  def button_classes(variant: :primary, size: :md)
    base = "inline-flex items-center justify-center gap-2 rounded-lg font-semibold " \
           "cursor-pointer " \
           "shadow-sm focus:outline-none focus:ring-2 focus:ring-offset-2 " \
           "active:scale-[0.98] transition duration-150 " \
           "disabled:opacity-50 disabled:cursor-not-allowed disabled:hover:shadow-sm"

    size_classes = case size
    when :sm then "px-3 py-1.5 text-xs"
    when :lg then "px-6 py-2.5 text-base"
    else          "px-4 py-2 text-sm"
    end

    variant_classes = case variant
    when :primary
      "bg-indigo-600 text-white hover:bg-indigo-700 hover:shadow-md " \
      "focus:ring-indigo-500 disabled:hover:bg-indigo-600"
    when :emerald
      "bg-emerald-600 text-white hover:bg-emerald-700 hover:shadow-md " \
      "focus:ring-emerald-500 disabled:hover:bg-emerald-600"
    when :danger
      "bg-red-600 text-white hover:bg-red-700 hover:shadow-md " \
      "focus:ring-red-500 disabled:hover:bg-red-600"
    when :secondary
      "border border-slate-300 bg-white text-slate-700 " \
      "hover:bg-slate-50 hover:border-slate-400 hover:text-slate-900 " \
      "focus:ring-slate-400"
    when :ghost
      "text-slate-700 hover:bg-slate-100 hover:text-slate-900 " \
      "focus:ring-slate-400 shadow-none"
    else
      "bg-indigo-600 text-white hover:bg-indigo-700 focus:ring-indigo-500"
    end

    [base, size_classes, variant_classes].join(" ")
  end
end