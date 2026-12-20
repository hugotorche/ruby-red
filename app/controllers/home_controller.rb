class HomeController < ApplicationController
  def index
    redirect_to book_path(current_user.handle) if user_signed_in?
  end

  def log
  end
end
