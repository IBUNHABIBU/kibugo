json.extract! supplier, :id, :name, :phone, :email, :place, :note, :created_at, :updated_at
json.url supplier_url(supplier, format: :json)
