class MapPointsController < ApplicationController
  before_action :set_map_point, only: %i[ show edit update destroy confirm save move ]
  before_action :authenticate_user!, except: %i[ index show save ]
  before_action :correct_user, only: %i[ edit update destroy confirm move ]

  def index
    if user_signed_in?
      redirect_to book_path(current_user.handle)
    else
      redirect_to root_path
    end
  end

  def show
    redirect_to city_book_path(@map_point.user.handle, @map_point.city_slug)
  end

  def new
    @map_point = current_user.map_points.build(map_point_params)
    @map_point.kind = "eat" if @map_point.kind.blank?
    @map_point.normalize_country
  end

  def edit
    @map_point.assign_attributes(map_point_params) if params[:map_point].present?
    @map_point.normalize_country
  end

  def create
    @map_point = current_user.map_points.build(map_point_params)

    if @map_point.save
      redirect_to city_book_path(current_user.handle, @map_point.city_slug), notice: "Saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @map_point.update(map_point_params)
      redirect_to city_book_path(current_user.handle, @map_point.city_slug), notice: "Saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def confirm
    @map_point.update_columns(confirmed_at: Time.current, updated_at: Time.current)
    redirect_to city_book_path(current_user.handle, @map_point.city_slug), notice: "Still there."
  end

  def move
    direction = params[:direction].to_s
    if %w[up down].include?(direction) && @map_point.move_in_town(direction)
      flash[:moved_place_id] = @map_point.id
      redirect_to city_book_path(current_user.handle, @map_point.city_slug, anchor: "place-#{@map_point.id}"), notice: "Moved.", status: :see_other
    else
      redirect_to city_book_path(current_user.handle, @map_point.city_slug), status: :see_other
    end
  end

  def save
    unless user_signed_in?
      session[:pending_save_place_id] = @map_point.id
      redirect_to new_user_session_path, notice: "Sign in to save."
      return
    end

    if current_user.id == @map_point.user_id
      redirect_to city_book_path(current_user.handle, @map_point.city_slug)
      return
    end

    copy = @map_point.save_copy_for(current_user)
    if copy&.persisted?
      notice = copy.previously_new_record? ? "Saved." : "Already in your book."
      redirect_to city_book_path(current_user.handle, copy.city_slug), notice: notice
    else
      redirect_to city_book_path(@map_point.user.handle, @map_point.city_slug), alert: "That place could not be saved."
    end
  end

  def destroy
    city_slug = @map_point.city_slug
    city_name = @map_point.city
    @map_point.destroy!
    if current_user.map_points.exists?(city: city_name)
      redirect_to city_book_path(current_user.handle, city_slug), status: :see_other, notice: "Gone."
    else
      redirect_to book_path(current_user.handle), status: :see_other, notice: "Gone."
    end
  end

  def correct_user
    @map_point = current_user.map_points.find_by(id: params[:id])
    redirect_to book_path(current_user.handle), notice: "That place is not yours." if @map_point.nil?
  end

  private

  def set_map_point
    @map_point = MapPoint.find(params.expect(:id))
  end

  def map_point_params
    params.fetch(:map_point, {}).permit(:name, :country, :city, :kind, :short_description)
  end
end
