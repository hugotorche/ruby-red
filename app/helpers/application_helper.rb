module ApplicationHelper
  def lodging_guide_path(guide, **options)
    guide_book_path(guide.user.handle, guide.slug, guide.share_token, options)
  end

  def lodging_print_path(guide)
    guide_print_path(guide.user.handle, guide.slug, guide.share_token)
  end

  def lodging_order_path(guide)
    guide_order_path(guide.user.handle, guide.slug, guide.share_token)
  end

  def place_photo_src(place)
    options = { v: place.photo_updated_at.to_i }
    options[:token] = place.guide.share_token if place.guide
    place_photo_path(place, options)
  end

  def place_source_path(place)
    guide = place.source_guide
    if guide
      lodging_guide_path(guide)
    elsif place.source_town_alive?
      city_book_path(place.source_user.handle, place.city_slug)
    else
      book_path(place.source_user.handle)
    end
  end
end
