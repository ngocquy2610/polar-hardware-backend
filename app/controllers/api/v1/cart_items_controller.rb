module Api
  module V1
    class CartItemsController < ApplicationController
      before_action :authenticate_user!
      def create
        cart = current_user.cart || current_user.create_cart!
        product = Product.find_by(id: cart_item_params[:product_id])

        unless product
          return render json: {error: "Product not found"}, status: :not_found
        end

        quantity = Integer(cart_item_params[:quantity].to_s, 10)
        return render json: {error: "Quantity must be greater than 0"},
                      status: :unprocessable_entity if quantity <= 0
        
        item = cart.cart_items.find_or_initialize_by(product: product)
        was_new = item.new_record?
        item.quantity = (item.quantity || 0) + quantity

        if item.save
          render json: {
            cart_item: {
              id: item.id,
              product_id: item.product_id,
              quantity: item.quantity
            }
          }, status: was_new ? :created : :ok
        else
          render json: {error: item.errors.full_messages}, status: :unprocessable_entity
        end
      rescue ArgumentError
        render json: { error: "Quantity must be a positive integer" },
               status: :unprocessable_entity
      end

      def update
        cart = current_user.cart
        return render json: { error: "Cart not found" }, status: :not_found unless cart

        item = cart.cart_items.find_by(id: params[:id])
        return render json: { error: "Cart item not found" }, status: :not_found unless item

        if item.update(quantity: cart_item_params[:quantity])
          render json: {
            cart_item: {
              id: item.id,
              product_id: item.product_id,
              quantity: item.quantity
            }
          }, status: :ok
        else
          render json: { errors: item.errors.full_messages },
                status: :unprocessable_entity
        end
      end

      def destroy
        cart = current_user.cart
        return render json: { error: "Cart not found" }, status: :not_found unless cart

        item = cart.cart_items.find_by(id: params[:id])
        return render json: { error: "Cart item not found" }, status: :not_found unless item

        if item.destroy
          render json: {
            message: "Item deleted successfully"
          }, status: :ok
        else
          render json: {
            message: "Fail to delete item",
            error: item.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def cart_item_params
        params.require(:cart_item).permit(:product_id, :quantity)
      end
    end
  end
end
