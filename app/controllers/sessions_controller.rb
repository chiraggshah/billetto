# frozen_string_literal: true

class SessionsController < ApplicationController
  def new
    redirect_to root_path if signed_in?
  end

  def create
    email = params[:email]
    password = params[:password]

    if email.blank? || password.blank?
      return render_with_alert("Email and password are required")
    end

    result = ClerkAuthService.new(email, password).call

    unless result.success?
      return render_with_alert(result.error_message)
    end

    session[:user] = { id: result.user.id, email: email }
    flash[:notice] = result.notice_message
    redirect_to root_path
  end

  def destroy
    session[:user] = nil
    redirect_to root_path, notice: "Signed out successfully"
  end

  private

  def render_with_alert(msg)
    flash[:alert] = msg
    render :new, status: :unprocessable_entity
  end
end
