module Api
  module V1
    class CartsController < ApplicationController
      before_action :authenticate_user!

      def show
        cart = current_user.cart || current_user.create_cart!

        render json: {
          cart: cart.as_json(
            include: {
              cart_items: {
                only: [:id, :product_id, :quantity],
                include: {
                  product: { only: [:id, :name, :price] }
                }
              }
            }
          )
        }, status: :ok
      end
    end
  end
end