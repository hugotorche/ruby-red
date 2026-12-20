Geocoder.configure(
  lookup: :nominatim,
  timeout: 5,
  units: :km,
  http_headers: { "User-Agent" => "Ruby Red (https://ruby-red.fly.dev)" },
  cache: Rails.cache
)
