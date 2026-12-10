require "test_helper"

class Api::V1::AuthenticationTest < ActionDispatch::IntegrationTest
  test "unauthenticated current user request returns JSON 401" do
    get "/api/v1/me", as: :json

    assert_response :unauthorized
    assert_equal "application/json", response.media_type
    assert_equal "Authentication required", response.parsed_body.fetch("error")
  end

  test "sign in creates a session and returns the current user" do
    user = create_user
    token = csrf_token

    post "/api/v1/auth/sign_in",
      params: { email: user.email, password: "password123" },
      headers: { "X-CSRF-Token" => token },
      as: :json

    assert_response :success
    assert_equal user.id, response.parsed_body.dig("user", "id")
    assert_includes response.headers["Set-Cookie"], "HttpOnly"

    get "/api/v1/me", as: :json

    assert_response :success
    assert_equal user.email, response.parsed_body.dig("user", "email")
  end

  test "invalid credentials return JSON 401" do
    user = create_user

    post "/api/v1/auth/sign_in",
      params: { email: user.email, password: "incorrect-password" },
      headers: { "X-CSRF-Token" => csrf_token },
      as: :json

    assert_response :unauthorized
    assert_equal "Invalid email or password", response.parsed_body.fetch("error")
  end

  test "sign up creates an authenticated user and sign out ends the session" do
    token = csrf_token

    post "/api/v1/auth/sign_up",
      params: {
        full_name: "New Customer",
        phone: unique_phone,
        email: "customer-#{SecureRandom.hex(4)}@example.com",
        password: "password123",
        password_confirmation: "password123"
      },
      headers: { "X-CSRF-Token" => token },
      as: :json

    assert_response :created
    assert_equal "customer", response.parsed_body.dig("user", "role")

    get "/api/v1/me", as: :json
    assert_response :success

    delete "/api/v1/auth/sign_out",
      headers: { "X-CSRF-Token" => csrf_token },
      as: :json

    assert_response :no_content
    get "/api/v1/me", as: :json
    assert_response :unauthorized
  end

  test "invalid signup data returns JSON 422" do
    post "/api/v1/auth/sign_up",
      params: { full_name: "", phone: "invalid", email: "bad", password: "123" },
      headers: { "X-CSRF-Token" => csrf_token },
      as: :json

    assert_response :unprocessable_entity
    assert response.parsed_body.fetch("error").present?
    assert response.parsed_body.fetch("details").any?
  end

  test "write requests reject invalid CSRF tokens" do
    post "/api/v1/auth/sign_in",
      params: { email: "nobody@example.com", password: "password123" },
      headers: { "X-CSRF-Token" => "invalid" },
      as: :json

    assert_response :unprocessable_entity
    assert_equal "Invalid CSRF token", response.parsed_body.fetch("error")
  end

  test "Vite origin passes CSRF origin validation through the dev proxy" do
    host! "localhost:5174"
    user = create_user

    post "/api/v1/auth/sign_in",
      params: { email: user.email, password: "password123" },
      headers: {
        "X-CSRF-Token" => csrf_token,
        "Origin" => "http://localhost:5174"
      },
      as: :json

    assert_response :success

    delete "/api/v1/auth/sign_out",
      headers: {
        "X-CSRF-Token" => csrf_token,
        "Origin" => "http://attacker.example"
      },
      as: :json

    assert_response :unprocessable_entity
  end

  private

  def csrf_token
    get "/api/v1/csrf", as: :json
    assert_response :success
    response.parsed_body.fetch("csrf_token")
  end

  def create_user
    User.create!(
      full_name: "Existing Customer",
      phone: unique_phone,
      email: "user-#{SecureRandom.hex(4)}@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  def unique_phone
    "9#{SecureRandom.random_number(100_000_000).to_s.rjust(8, '0')}"
  end
end