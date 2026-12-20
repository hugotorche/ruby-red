class BooksController < ApplicationController
  def show
    @user = User.find_by!(handle: params[:handle].to_s.downcase)
    @owner = user_signed_in? && current_user.id == @user.id
    @groups = @user.map_points.order(:city, :name).group_by(&:city_slug)
  end
end
