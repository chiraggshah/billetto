Clerk.configure do |c|
  c.secret_key = ENV["CLERK_SECRET_KEY"] if ENV["CLERK_SECRET_KEY"].present?
  c.logger = Rails.logger if Rails.env.development?
end
