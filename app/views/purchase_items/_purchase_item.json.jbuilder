json.extract! purchase_item, :id, :quantity, :unit_cost, :purchase_id, :variant_id, :line_total, :created_at, :updated_at
json.url purchase_item_url(purchase_item, format: :json)
