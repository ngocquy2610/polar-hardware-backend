require "test_helper"

class Api::V1::AddressesTest < ActionDispatch::IntegrationTest
  test "authenticated user can create an address with nested JSON params" do
    user = create_user
    sign_in_user(user)
    token = csrf_token

    post "/api/v1/addresses",
      params: {
        address: {
          full_name: "Address Recipient",
          phone: unique_phone,
          street_line_1: "123 Market Street",
          ward: "Central Ward",
          city: "Metro City",
          is_default: true
        }
      },
      headers: { "X-CSRF-Token" => token },
      as: :json

    assert_response :created
    assert_equal user.id, response.parsed_body.dig("address", "user_id")
    assert_equal "123 Market Street", response.parsed_body.dig("address", "street_line_1")
    assert_equal true, response.parsed_body.dig("address", "is_default")
  end

  test "address creation requires authentication" do
    token = csrf_token

    post "/api/v1/addresses",
      params: { address: { full_name: "Recipient" } },
      headers: { "X-CSRF-Token" => token },
      as: :json

    assert_response :unauthorized
    assert_equal "Authentication required", response.parsed_body.fetch("error")
  end

  test "index returns only the current user's addresses with default first" do
    user = create_user
    sign_in_user(user)
    default_address = user.addresses.create!(
      full_name: "Default Recipient",
      phone: unique_phone,
      street_line_1: "Default Street",
      ward: "Central Ward",
      city: "Metro City",
      is_default: true
    )
    user.addresses.create!(
      full_name: "Other Recipient",
      phone: unique_phone,
      street_line_1: "Other Street",
      ward: "North Ward",
      city: "Metro City",
      is_default: false
    )
    other_user = create_user
    other_user.addresses.create!(
      full_name: "Private Recipient",
      phone: unique_phone,
      street_line_1: "Private Street",
      ward: "West Ward",
      city: "Other City",
      is_default: true
    )

    get "/api/v1/addresses", as: :json

    assert_response :success
    addresses = response.parsed_body.fetch("addresses")
    assert_equal 2, addresses.length
    assert_equal default_address.id, addresses.first.fetch("id")
    assert addresses.first.fetch("is_default")
    assert_not addresses.any? { |address| address["street_line_1"] == "Private Street" }
  end

  test "user can read and update their own address" do
    user = create_user
    sign_in_user(user)
    address = create_address(user)

    get "/api/v1/addresses/#{address.id}", as: :json

    assert_response :success
    assert_equal address.id, response.parsed_body.dig("address", "id")

    patch "/api/v1/addresses/#{address.id}",
      params: { address: { street_line_1: "Updated Street" } },
      headers: { "X-CSRF-Token" => csrf_token },
      as: :json

    assert_response :success
    assert_equal "Updated Street", response.parsed_body.dig("address", "street_line_1")
  end

  test "user cannot read or update another user's address" do
    user = create_user
    sign_in_user(user)
    address = create_address(create_user)

    get "/api/v1/addresses/#{address.id}", as: :json
    assert_response :not_found

    patch "/api/v1/addresses/#{address.id}",
      params: { address: { street_line_1: "Hijacked Street" } },
      headers: { "X-CSRF-Token" => csrf_token },
      as: :json
    assert_response :not_found
  end

  private

  def csrf_token
    get "/api/v1/csrf", as: :json
    assert_response :success
    response.parsed_body.fetch("csrf_token")
  end

  def sign_in_user(user)
    post "/api/v1/auth/sign_in",
      params: { email: user.email, password: "password123" },
      headers: { "X-CSRF-Token" => csrf_token },
      as: :json

    assert_response :success
  end

  def create_user
    User.create!(
      full_name: "Address Owner",
      phone: unique_phone,
      email: "address-owner-#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def create_address(user)
    user.addresses.create!(
      full_name: "Address Recipient",
      phone: unique_phone,
      street_line_1: "Existing Street",
      ward: "Central Ward",
      city: "Metro City",
      is_default: false
    )
  end

  def unique_phone
    "9#{SecureRandom.random_number(100_000_000).to_s.rjust(8, '0')}"
  end
end