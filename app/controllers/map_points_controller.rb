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
    redirect_to place_home_path(@map_point)
  end

  def new
    @map_point = current_user.map_points.build(map_point_params)
    unless assign_guide_from_params
      redirect_to book_path(current_user.handle), notice: "That lodging is not yours."
      return
    end
    @map_point.kind = "eat" if @map_point.kind.blank? || !@map_point.kind_choices.include?(@map_point.kind)
    @map_point.normalize_country
  end

  def edit
    @map_point.assign_attributes(map_point_params.except(:guide_id)) if params[:map_point].present?
    @map_point.normalize_country
  end

  def create
    @map_point = current_user.map_points.build(map_point_params)
    unless assign_guide_from_params
      @map_point.errors.add(:guide, "is not yours")
      render :new, status: :unprocessable_entity
      return
    end

    if @map_point.save
      redirect_to place_home_path(@map_point), notice: "Saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @map_point.update(map_point_params.except(:guide_id))
      redirect_to place_home_path(@map_point), notice: "Saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def confirm
    @map_point.update_columns(confirmed_at: Time.current, updated_at: Time.current)
    redirect_to place_home_path(@map_point), notice: "Still there."
  end

  def move
    direction = params[:direction].to_s
    if %w[up down].include?(direction) && @map_point.move_in_list(direction)
      flash[:moved_place_id] = @map_point.id
      redirect_to place_home_path(@map_point, anchor: "place-#{@map_point.id}"), notice: "Moved.", status: :see_other
    else
      redirect_to place_home_path(@map_point), status: :see_other
    end
  end

  def save
    unless user_signed_in?
      session[:pending_save_place_id] = @map_point.id
      redirect_to new_user_session_path, notice: "Sign in to save."
      return
    end

    if current_user.id == @map_point.user_id
      redirect_to place_home_path(@map_point)
      return
    end

    copy = @map_point.save_copy_for(current_user)
    if copy&.persisted?
      notice = copy.previously_new_record? ? "Saved." : "Already in your book."
      redirect_to city_book_path(current_user.handle, copy.city_slug), notice: notice
    else
      redirect_to place_home_path(@map_point), alert: "That place could not be saved."
    end
  end

  def destroy
    guide = @map_point.guide
    city_slug = @map_point.city_slug
    city_name = @map_point.city
    @map_point.destroy!
    if guide
      redirect_to guide_book_path(current_user.handle, guide.slug, guide.share_token), status: :see_other, notice: "Gone."
    elsif current_user.map_points.where(guide_id: nil).exists?(city: city_name)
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
    params.fetch(:map_point, {}).permit(:name, :country, :city, :kind, :short_description, :guide_id, :photo, :remove_photo)
  end

  def assign_guide_from_params
    guide_id = @map_point.guide_id.presence || params.dig(:map_point, :guide_id)
    return true if guide_id.blank?

    guide = current_user.guides.find_by(id: guide_id)
    return false if guide.nil?

    @map_point.guide = guide
    @map_point.country = guide.country
    @map_point.city = guide.city
    true
  end

  def place_home_path(point, anchor: nil)
    options = {}
    options[:anchor] = anchor if anchor.present?
    if point.guide
      guide_book_path(point.user.handle, point.guide.slug, point.guide.share_token, options)
    else
      city_book_path(point.user.handle, point.city_slug, options)
    end
  end
end
