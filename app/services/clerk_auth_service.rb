# frozen_string_literal: true

class ClerkAuthService
  Result = Struct.new(:success?, :user, :error_message, :notice_message)

  def initialize(email, password)
    @sdk = Clerk::SDK.new
    @password = password
    @input_email = email
    @error_message = nil
    @notice_message = nil
    @user = nil
  end

  def call
    @user = find_user
    @user.nil? ? create_user : authenticate_user

    return failure(@error_message) if @error_message.present?

    success(@user, @notice_message)
  rescue => e
    Rails.logger.error "ClerkAuthService error: #{e.message}"
    failure("Authentication failed. Please try again.")
  end

  private

  def find_user
    users = @sdk.users.get_user_list(email_address: [ @input_email ]) || []

    ## for some reason the API doesn't filter with the email provided. It returns all users.
    ## So we need to filter the users by the email address.
    users.find do |u|
      u.email_addresses.map(&:email_address).include?(@input_email)
    end
  end

  def create_user
    req = ClerkHttpClient::CreateUserRequest.new(email_address: [ @input_email ], password: @password)
    @user = @sdk.users.create_user(req)
    @notice_message = "Account created successfully"
  rescue => e
    Rails.logger.error "Clerk user creation error: #{e.message}"
    @error_message = clerk_api_error(e)
  end

  def authenticate_user
    opts = { verify_password_request: ClerkHttpClient::VerifyPasswordRequest.new(password: @password) }
    result = @sdk.users.verify_password(@user.id, opts)

    unless result.verified
      @error_message = "Invalid email or password"
    end
  rescue => e
    Rails.logger.error "Clerk password verification error: #{e.message}"
    @error_message = "Invalid email or password"
  end

  def clerk_api_error(e)
    JSON.parse(e.response_body).dig("errors", 0, "message") rescue "Failed to create account"
  end

  def success(user, notice)
    Result.new(true, user, nil, notice)
  end

  def failure(msg)
    Result.new(false, nil, msg, nil)
  end
end
