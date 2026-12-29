module ApplicationHelper
  def place_source_path(place)
    guide = place.source_guide
    if guide
      guide_book_path(guide.user.handle, guide.slug)
    elsif place.source_town_alive?
      city_book_path(place.source_user.handle, place.city_slug)
    else
      book_path(place.source_user.handle)
    end
  end
end
