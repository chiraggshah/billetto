# frozen_string_literal: true

require "test_helper"

class IngestEventsServiceTest < ActiveSupport::TestCase
  def setup
    @service = IngestEventsService.new
  end

  def test_call_should_ingest_events
    stub_billetto_api("public/events", mock_response(2), query: { limit: 2 })

    assert_difference "Event.count", 2 do
      @service.call(limit: 2)
    end
  end

  private

    def mock_response(count)
      { "data" => mock_events(count) }
    end

    def mock_events(count)
      (1..count).map do |i|
        {
          "id" => i,
          "title" =>
          "Event #{i}",
          "description" => "Description #{i}",
          "image_link" => "https://example.com/image.jpg",
          "startdate" => Time.now,
          "enddate" => Time.now + 1.hour,
          "state" => Event.states.keys.sample
        }
      end
    end
end
