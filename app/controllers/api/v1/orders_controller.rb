module Api
  module V1
    class OrdersController < ApplicationController
      class CheckoutError < StandardError; end

      before_action :authenticate_user!

      def create
        cart = current_user.cart
        return render json: { error: "Cart not found" },
                      status: :not_found unless cart

        address = current_user.addresses.find_by(id: order_params[:address_id])
        return render json: { error: "Address not found" },
                      status: :not_found unless address

        order = nil

        Order.transaction do
          cart.lock!

          # Đọc lại sau khi lock cart; request checkout thứ hai có thể thấy cart đã trống.
          cart_items = cart.cart_items.includes(:product).order(:id).to_a
          raise CheckoutError, "Cart is empty" if cart_items.empty?

          inventories = Inventory
            .where(product_id: cart_items.map(&:product_id))
            .order(:product_id)
            .lock
            .index_by(&:product_id)

          cart_items.each do |item|
            inventory = inventories[item.product_id]

            raise CheckoutError, "#{item.product.name}: inventory not found" unless inventory
            unless item.product.active? && item.product.available?
              raise CheckoutError, "#{item.product.name} is not available"
            end
            if inventory.quantity < item.quantity
              raise CheckoutError, "Not enough stock for #{item.product.name}"
            end
          end

          order = Order.new(
            user: current_user,
            address: address,
            shipping_fee: 0
          )

          cart_items.each do |item|
            inventory = inventories.fetch(item.product_id)
            inventory.update!(quantity: inventory.quantity - item.quantity)

            order.order_items.build(
              product: item.product,
              quantity: item.quantity,
              unit_price: item.product.price
            )
          end

          order.save!
          cart_items.each(&:destroy!)
        end

        render json: {
          order: order.as_json(
            include: {
              order_items: {
                only: [:id, :product_id, :product_name, :sku, :unit_price, :quantity]
              }
            }
          )
        }, status: :created
      rescue CheckoutError => error
        render json: { error: error.message }, status: :unprocessable_entity
      rescue ActiveRecord::RecordInvalid => error
        render json: { errors: error.record.errors.full_messages },
               status: :unprocessable_entity
      end

      private

      def order_params
        params.require(:order).permit(:address_id)
      end
    end
  end
end