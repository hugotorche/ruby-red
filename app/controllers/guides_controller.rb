class GuidesController < ApplicationController
  before_action :authenticate_user!, except: %i[ show print ]
  before_action :set_owned_guide, only: %i[ edit update destroy ]
  before_action :load_public_guide, only: %i[ show print reorder ]
  before_action :require_guide_owner, only: :reorder

  def show
    count_guest_visit
  end

  def print
    @guide_url = "#{request.base_url}#{guide_book_path(@user.handle, @guide.slug, @guide.share_token)}"
    @qr_png = QrCode.png_data_uri(@guide_url)
  end

  def new
    @guide = current_user.guides.build
  end

  def create
    @guide = current_user.guides.build(guide_params)
    if @guide.save
      redirect_to guide_book_path(current_user.handle, @guide.slug, @guide.share_token), notice: "Saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @guide.update(guide_params)
      redirect_to guide_book_path(current_user.handle, @guide.slug, @guide.share_token), notice: "Saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @guide.destroy!
    redirect_to book_path(current_user.handle), status: :see_other, notice: "Gone."
  end

  def reorder
    if MapPoint.rewrite_guide_order(@guide, params[:place_ids])
      redirect_to guide_book_path(@user.handle, @guide.slug, @guide.share_token), notice: "Moved.", status: :see_other
    else
      redirect_to guide_book_path(@user.handle, @guide.slug, @guide.share_token), alert: "That order could not be saved.", status: :see_other
    end
  end

  private

  def set_owned_guide
    @guide = current_user.guides.find_by(id: params[:id])
    redirect_to book_path(current_user.handle), notice: "That lodging is not yours." if @guide.nil?
  end

  def load_public_guide
    @user = User.find_by!(handle: params[:handle].to_s.downcase)
    @guide = @user.guides.find_by!(slug: params[:slug].to_s.downcase)
    raise ActiveRecord::RecordNotFound unless @guide.share_token_matches?(params[:token])

    hide_from_search
    @owner = user_signed_in? && current_user.id == @user.id
    @places = @guide.places_in_order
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

  def count_guest_visit
    return if @owner
    return if counted_guide_ids.include?(@guide.id)

    @guide.record_guest_visit
    session[:counted_guide_ids] = counted_guide_ids + [ @guide.id ]
    @guide.visit_count = @guide.visit_count.to_i + 1
  end

  def require_guide_owner
    unless current_user.id == @user.id
      redirect_to book_path(current_user.handle), notice: "That lodging is not yours."
    end
  end

  def counted_guide_ids
    Array(session[:counted_guide_ids]).map(&:to_i)
  end

  def hide_from_search
    response.set_header("X-Robots-Tag", "noindex, nofollow")
  end

  def guide_params
    permitted = [ :name, :welcome_note, :arrival, :wifi, :parking, :house_rules ]
    permitted += [ :country, :city ] if action_name == "create"
    params.require(:guide).permit(permitted)
  end
end
