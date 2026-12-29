class CitiesController < ApplicationController
  before_action :authenticate_user!, only: :reorder

  def show
    load_town
  end

  def reorder
    load_town
    unless current_user.id == @user.id
      redirect_to book_path(current_user.handle), notice: "That town is not yours."
      return
    end

    if MapPoint.rewrite_town_order(@user, params[:city], params[:place_ids])
      redirect_to city_book_path(@user.handle, params[:city]), notice: "Moved.", status: :see_other
    else
      redirect_to city_book_path(@user.handle, params[:city]), alert: "That order could not be saved.", status: :see_other
    end
  end

  private

  def load_town
    @user = User.find_by!(handle: params[:handle].to_s.downcase)
    @places = MapPoint.for_town(@user, params[:city])
    raise ActiveRecord::RecordNotFound if @places.empty?

    @city_name = @places.first.city
    @country_code = @places.first.country
    @owner = user_signed_in? && current_user.id == @user.id
    @map_points = @places.filter_map do |point|
      next if point.latitude.blank? || point.longitude.blank?

      {
        name: point.name,
        note: point.short_description.to_s,
        kind: point.kind_label,
        latitude: point.latitude.to_f,
        longitude: point.longitude.to_f
      }
    end
  end
end
