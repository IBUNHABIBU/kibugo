# app/helpers/navigation_helper.rb
module NavigationHelper
  NAVIGATION = [
    { label: "Dashboard", path: :root_path,      icon: :home,            rule: ->(_u) { true } },
    { label: "Customers", path: :customers_path, icon: :users,           rule: ->(_u) { true } },
    
    { label: "Users", path: :users_path, icon: :users,           rule: ->(_u) { true } },
    
    # { label: "Sales",     path: :sales_path,     icon: :shopping_cart,   rule: ->(_u) { true } },
    # { label: "Inventory", path: :spares_path,    icon: :cube,            rule: ->(_u) { true } },

    { label: "Expenses",  path: :expenses_path,  icon: :receipt_percent, rule: ->(_u) { true } },
  
    { label: "Sales", path: :sales_path, icon: :shopping_cart, rule: ->(_u) { true } },
    # { label: "Reports",   path: :reports_path,   icon: :chart_bar,       rule: ->(u) { u&.admin? } },
    { label: "Users",     path: :users_path,     icon: :cog_6_tooth,     rule: ->(u) { u&.admin? } }
    # { label: "Settings",  path: :settings_path,  icon: :cog_8_tooth,     rule: ->(u) { u&.super_admin? } }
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
        heroicon(item[:icon].to_sym, variant: :outline, options: { class: "h-5 w-5" }),
        content_tag(:span, item[:label])
      ])
    end
  end
end
end