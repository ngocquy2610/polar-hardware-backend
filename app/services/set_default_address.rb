class SetDefaultAddress
  def self.call(user:, address:)
    user.with_lock do
      selected_address = user.addresses.lock.find(address.id)

      user.addresses
          .where(is_default: true)
          .where.not(id: selected_address.id)
          .update_all(is_default: false, updated_at: Time.current)

      selected_address.update!(is_default: true)
    end
  end
end