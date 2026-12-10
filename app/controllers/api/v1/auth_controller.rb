module Api
  module V1
    class AuthController < ApplicationController
      def create
        user = User.find_for_database_authentication(email: params[:email])

        if user&.valid_password?(params[:password].to_s) && user.active?
          sign_in(:user, user)
          render json: { user: render_current_user(user) }, status: :ok
        else
          render json: { error: "Invalid email or password" }, status: :unauthorized
        end
      end

      def register
        user = User.new(sign_up_params)

        if user.save
          sign_in(:user, user)
          render json: { user: render_current_user(user) }, status: :created
        else
          render json: {
            error: "Unable to create account",
            details: user.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      def destroy
        sign_out(:user)
        head :no_content
      end

      private

      def sign_up_params
        params.permit(:full_name, :phone, :email, :password, :password_confirmation)
      end
    end
  end
end