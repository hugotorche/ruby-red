class MapPointsController < ApplicationController
  before_action :set_map_point, only: %i[ show edit update destroy confirm ]
  before_action :authenticate_user!, except: %i[ index show ]
  before_action :correct_user, only: %i[ edit update destroy confirm ]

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
