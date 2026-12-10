module Api
  module V1
    class AddressesController < ApplicationController
      before_action :authenticate_user!
      before_action :set_address, only: [:show, :update, :destroy]

      def index
        authorize Address
        addresses = policy_scope(Address).order(is_default: :desc, id: :desc)
        render json: {
          addresses: addresses
        }, status: :ok
      end

      def show
        authorize @address
        render json: {
          address: @address
        }, status: :ok
      end

      def create
        authorize Address
        address = current_user.addresses.build(address_params)

        if address.save
          render json: {
            address: address,
            message: "Address created successfully"
          }, status: :created
        else
          render json: {
            message: "Fail to create address",
            error: address.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      def update
        authorize @address
        if @address.update(address_params)
          render json: {
            address: @address,
            message: "Address updated successfully"
          }, status: :ok
        else
          render json: {
            message: "Fail to update address",
            error: @address.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      def destroy
        authorize @address
        if @address.destroy
          render json: {
            message: "Address deleted successfully"
          }, status: :ok
        else
          render json: {
            message: "Fail to delete address",
            error: @address.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def set_address
        @address = policy_scope(Address).find_by(id: params[:id])
        if @address.nil?
          render json: {
            error: "Address not found"
          }, status: :not_found
          return
        end
      end

      def address_params
        params.require(:address).permit(:full_name, :phone, :ward, :city, :street_line_1, :is_default)
      end
    end
  end
end 