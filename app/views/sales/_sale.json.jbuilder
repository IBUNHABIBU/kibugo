json.extract! sale, :id, :user_id, :total, :payment_method, :created_at, :updated_at
json.url sale_url(sale, format: :json)
