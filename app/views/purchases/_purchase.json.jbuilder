json.extract! purchase, :id, :user_id, :supplier_id, :date, :total, :notes, :created_at, :updated_at
json.url purchase_url(purchase, format: :json)
