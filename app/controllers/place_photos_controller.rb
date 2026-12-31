class PlacePhotosController < ApplicationController
  def show
    place = MapPoint.find(params.expect(:id))
    raise ActiveRecord::RecordNotFound unless photo_visible?(place)

    photo = place.place_photo
    raise ActiveRecord::RecordNotFound if photo.blank?

    if place.guide_id.present?
      response.set_header("X-Robots-Tag", "noindex, nofollow")
      expires_in 1.hour, public: false
    else
      expires_in 1.day, public: true
    end

    send_data photo.data,
              type: "image/jpeg",
              disposition: "inline",
              filename: "place.jpg"
  end

  private

  def photo_visible?(place)
    return true if place.guide_id.blank?
    return true if user_signed_in? && current_user.id == place.user_id

    place.guide&.share_token_matches?(params[:token])
  end
end
