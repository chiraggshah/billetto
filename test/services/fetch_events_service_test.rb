# frozen_string_literal: true

require "test_helper"

class FetchEventsServiceTest < ActiveSupport::TestCase
  def setup
    @service = FetchEventsService.new
  end

  def test_call_should_return_events
    stub_billetto_api("public/events", mock_events(2), query: { limit: 2 })

    events = @service.call(limit: 2)
    assert_equal events.count, 2
  end

  def test_call_should_return_events_with_default_limit
    stub_billetto_api("public/events", mock_events(10), query: { limit: FetchEventsService::DEFAULT_LIMIT })

    events = @service.call
    assert_equal events.count, FetchEventsService::DEFAULT_LIMIT
  end

  private

    def mock_events(count)
      (1..count).map { |i| { "id" => i, "name" => "Event #{i}" } }
    end
end
