Geocoder.configure(
  lookup: :nominatim,
  timeout: 5,
  units: :km,
  http_headers: { "User-Agent" => "Locale (https://rails-veast.fly.dev)" },
  cache: Rails.cache
)
