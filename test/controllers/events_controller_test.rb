# frozen_string_literal: true

require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  def test_index
    get events_path
    assert_response :success
  end
end
