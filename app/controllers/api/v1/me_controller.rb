module Api
  module V1
    class MeController < ApplicationController
      before_action :authenticate_user!

      def show
        render json: { user: render_current_user(current_user) }
      end
    end
  end
end