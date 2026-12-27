class CitiesController < ApplicationController
  def show
    @user = User.find_by!(handle: params[:handle].to_s.downcase)
    @places = @user.map_points.includes(:source_user).where.not(city: nil).select { |point| point.city_slug == params[:city] }
    raise ActiveRecord::RecordNotFound if @places.empty?

    @places = @places.sort_by { |point| [ MapPoint::KINDS.index(point.kind) || 9, point.name.to_s.downcase ] }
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
