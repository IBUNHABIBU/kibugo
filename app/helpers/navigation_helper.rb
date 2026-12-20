# app/helpers/navigation_helper.rb
module NavigationHelper
  NAVIGATION = [
    { label: "Dashboard",  path: :root_path,       icon: :dashboard,  rule: ->(_u) { true } },
    { label: "Customers",  path: :customers_path,  icon: :users,      rule: ->(_u) { true } },
    { label: "Users",      path: :users_path,      icon: :users,      rule: ->(_u) { true } },
    { label: "Products",   path: :products_path,   icon: :products,   rule: ->(_u) { true } },
    { label: "Categories", path: :categories_path, icon: :categories, rule: ->(_u) { true } },
    { label: "Expenses",   path: :expenses_path,   icon: :expenses,   rule: ->(_u) { true } },
    { label: "Sales",      path: :sales_path,      icon: :sales,      rule: ->(_u) { true } },
  { label: "Purchases",  path: :purchases_path,  icon: :purchases,  rule: ->(_u) { true } },
    { label: "Reports",    path: :reports_path,       icon: :reports,    rule: ->(u) { u&.admin? } }
  ].freeze

  def navigation_items
    NAVIGATION.select { |item| item[:rule].call(current_user) }
  end

  def render_navigation(mobile: false)
    content_tag(:ul, class: "flex flex-col gap-1 p-3") do
      safe_join(navigation_items.map { |item| nav_item(item, mobile: mobile) })
    end
  end

  private

  def nav_item(item, mobile: false)
    path = public_send(item[:path])
    active = current_page?(path)

    classes = "group flex items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium transition-colors " \
              "#{active ? 'bg-indigo-600 text-white shadow-sm' : 'text-gray-300 hover:bg-gray-800 hover:text-white'}"

    link_data = mobile ? { action: "click->sidebar#close" } : {}

    content_tag(:li) do
      link_to path, class: classes, data: link_data do
        safe_join([
          value_icon(item[:icon], "h-5 w-5"),  # <--- Badilisha hii (kutoka heroicon)
          content_tag(:span, item[:label])
        ])
      end
    end
  end
end