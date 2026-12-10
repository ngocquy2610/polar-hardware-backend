class ApplicationController < ActionController::API
  include ActionController::RequestForgeryProtection
  include Pundit::Authorization # embed Pundit to Controller

  self.forgery_protection_origin_check = Rails.application.config.action_controller.forgery_protection_origin_check
  protect_from_forgery with: :exception

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  rescue_from ActionController::InvalidAuthenticityToken, with: :invalid_authenticity_token
  # Catch error when user not authorize

  before_action :configure_permitted_parameters,
                if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(
      :sign_up,
      keys: [:full_name, :phone]
    )

    devise_parameter_sanitizer.permit(
      :account_update,
      keys: [:full_name, :phone]
    )
  end

  def render_current_user(user)
    {
      id: user.id,
      email: user.email,
      full_name: user.full_name,
      phone: user.phone,
      role: user.role
    }
  end

  def authenticate_user!
    return if warden.authenticate(scope: :user)

    render json: { error: "Authentication required" }, status: :unauthorized
  end

  def invalid_authenticity_token
    render json: { error: "Invalid CSRF token" }, status: :unprocessable_entity
  end
end
