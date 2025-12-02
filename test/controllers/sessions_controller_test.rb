require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @email = "user@example.com"
    @password = "secret123"
  end

  def test_new_renders_success_when_signed_out
    get sign_in_path
    assert_response :success
  end

  def test_new_redirects_to_root_when_signed_in
    sign_in_via_service_stub

    get sign_in_path
    assert_redirected_to root_path
  end

  def test_create_renders_error_when_email_or_password_missing
    post sign_in_path, params: { email: "", password: "" }

    assert_response :unprocessable_entity
    assert_equal "Email and password are required", flash[:alert]
  end

  def test_create_sets_session_and_redirects_on_success
    user = OpenStruct.new(id: "user_123")
    result = ClerkAuthService::Result.new(true, user, nil, "Signed in successfully")

    fake_service = Minitest::Mock.new
    fake_service.expect :call, result

    ClerkAuthService.stub :new, ->(*) { fake_service } do
      post sign_in_path, params: { email: @email, password: @password }
    end
    assert_redirected_to root_path

    fake_service.verify
  end

  def test_create_renders_error_when_service_fails
    result = ClerkAuthService::Result.new(false, nil, "Invalid email or password", nil)

    fake_service = Minitest::Mock.new
    fake_service.expect :call, result

    ClerkAuthService.stub :new, ->(*) { fake_service } do
      post sign_in_path, params: { email: @email, password: @password }
    end

    assert_response :unprocessable_entity
    assert_equal "Invalid email or password", flash[:alert]

    fake_service.verify
  end

  def test_destroy_clears_session_and_redirects
    sign_in_via_service_stub

    delete sign_out_path

    assert_redirected_to root_path
    assert_equal "Signed out successfully", flash[:notice]
  end

  private

  def sign_in_via_service_stub
    user = OpenStruct.new(id: "user_123")
    result = ClerkAuthService::Result.new(true, user, nil, "Signed in successfully")

    fake_service = Minitest::Mock.new
    fake_service.expect :call, result

    ClerkAuthService.stub :new, ->(*) { fake_service } do
      post sign_in_path, params: { email: @email, password: @password }
    end

    fake_service.verify
  end
end
