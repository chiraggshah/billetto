# frozen_string_literal: true

class BillettoConnection
  BASE_API_URL = "https://billetto.dk/api/v3"

  def initialize
    @conn = Faraday.new(url: BASE_API_URL, headers: headers)
  end

  class Error < StandardError; end

  def get(path, params = {})
    response = @conn.get(path, params)
    response.success? ? JSON.parse(response.body) : response_error(response)
  rescue Faraday::Error => e
    connection_error(e)
  rescue JSON::ParserError => e
    response_parsing_error(e)
  end

  private

    def headers
      {
        "Api-Keypair" => keypair,
        "Content-Type" => "application/json",
        "Accept" => "application/json"
      }
    end

    def keypair
      "#{ENV["BILLETTO_ACCESS_KEY_ID"]}:#{ENV["BILLETTO_ACCESS_KEY_SECRET"]}"
    end

    def response_error(response)
      raise Error, "Billetto API request failed with status #{response.status}: #{response.body}"
    end

    def connection_error(e)
      raise Error, "Billetto connection error: #{e.message}"
    end

    def response_parsing_error(e)
      raise Error, "Billetto response parsing error: #{e.message}"
    end
end
