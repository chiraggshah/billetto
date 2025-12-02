class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :current_user, :signed_in?

  private

  def current_user
    @current_user ||= session[:user] if session[:user]
  end

  def signed_in?
    current_user.present?
  end

  def require_authentication
    redirect_to sign_in_path unless signed_in?
  end
end
