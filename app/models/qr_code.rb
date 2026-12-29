class QrCode
  def self.png_data_uri(text)
    png = RQRCode::QRCode.new(text.to_s).as_png(
      bit_depth: 1,
      border_modules: 2,
      color_mode: ChunkyPNG::COLOR_GRAYSCALE,
      color: "#1c2430",
      fill: "#fffdf8",
      size: 280
    )
    "data:image/png;base64,#{Base64.strict_encode64(png.to_s)}"
  end
end
