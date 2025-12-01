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

  def test_call_should_return_errors_if_events_are_invalid
    # fetch 1 event, by default it will fetch event with id 1
    stub_billetto_api("public/events", mock_response(1), query: { limit: 1 })
    @service.call(limit: 1)

    # fetch 2 events, by default it will fetch events with id 1 and 2
    stub_billetto_api("public/events", mock_response(2), query: { limit: 2 })

    assert_difference "Event.count" do
      @service.call(limit: 2)

      # should return 1 error because event with id 1 already exists
      assert_equal @service.instance_variable_get(:@errors).count, 1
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
