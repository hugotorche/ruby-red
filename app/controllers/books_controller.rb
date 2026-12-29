class BooksController < ApplicationController
  def show
    @user = User.find_by!(handle: params[:handle].to_s.downcase)
    @owner = user_signed_in? && current_user.id == @user.id
    town_places = @user.map_points.where(guide_id: nil)
    @groups = town_places.order(:city, :name).group_by(&:city_slug)
    @guides = @owner ? @user.guides.order(:name) : Guide.none
  end
end
