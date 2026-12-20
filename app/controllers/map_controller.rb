class MapController < ApplicationController
  before_action :authenticate_user!, only: :index

  def index
    redirect_to book_path(current_user.handle)
  end

  def demo
    redirect_to root_path
  end
end
