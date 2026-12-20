Geocoder.configure(
  lookup: :nominatim,
  timeout: 5,
  units: :km,
  http_headers: { "User-Agent" => "Veast (https://rails-veast.fly.dev)" },
  cache: Rails.cache
)
