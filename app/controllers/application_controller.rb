class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :handle ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :handle ])
  end

  def after_sign_in_path_for(resource)
    finish_pending_save(resource) || super
  end

  def after_sign_up_path_for(resource)
    finish_pending_save(resource) || super
  end

  def finish_pending_save(resource)
    place_id = session.delete(:pending_save_place_id)
    return if place_id.blank?

    place = MapPoint.find_by(id: place_id)
    unless place
      flash[:alert] = "That place is gone."
      return book_path(resource.handle)
    end

    copy = place.save_copy_for(resource)
    if copy&.persisted?
      flash[:notice] = copy.previously_new_record? ? "Saved." : "Already in your book."
      city_book_path(resource.handle, copy.city_slug)
    else
      flash[:alert] = "That place could not be saved."
      city_book_path(place.user.handle, place.city_slug)
    end
  end
end
