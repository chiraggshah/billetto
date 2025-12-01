# frozen_string_literal: true

class FetchEventsService
  EVENTS_URL = "public/events"
  DEFAULT_LIMIT = 10

  def initialize
    @conn = BillettoConnection.new
  end

  def call(limit: DEFAULT_LIMIT)
    @conn.get(EVENTS_URL, { limit: }) || { "data" => [] }
  end
end
