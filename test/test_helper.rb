ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"
require "minitest/mock"

WebMock.disable_net_connect!(allow_localhost: true)

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...

    # Helper method to stub Billetto API calls
    def stub_billetto_api(path, response_body, status: 200, query: {})
      url = "#{BillettoConnection::BASE_API_URL}/#{path}"
      stub_request(:get, url)
        .with(
          query: query,
          headers: {
            "Api-Keypair" => /.*:.*/,
            "Content-Type" => "application/json",
            "Accept" => "application/json"
          }
        )
        .to_return(
          status: status,
          body: response_body.to_json,
          headers: { "Content-Type" => "application/json" }
        )
    end
  end
end
