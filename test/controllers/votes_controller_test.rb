# frozen_string_literal: true

require "test_helper"

class VotesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @event = Event.create!(title: "Test Event", billetto_id: "test_123", state: :published)
    @user_id = "user_123"
    @event_store = Rails.configuration.event_store
    @stream_name = "Event$#{@event.id}"
  end

  def test_create_requires_authentication
    post event_votes_path(@event)
    assert_redirected_to sign_in_path
  end

  def test_create_publishes_upvote_event_when_user_has_not_voted
    sign_in_user

    assert_difference -> { @event_store.read.stream(@stream_name).of_type(EventUpvoted).to_a.count }, 1 do
      post event_votes_path(@event), headers: turbo_stream_headers
    end

    assert_response :success
  end

  def test_create_does_not_publish_duplicate_upvote_event
    sign_in_user

    # First vote
    post event_votes_path(@event), headers: turbo_stream_headers
    assert_response :success

    # Second vote - should not publish another event
    assert_no_difference -> { @event_store.read.stream(@stream_name).of_type(EventUpvoted).to_a.count } do
      post event_votes_path(@event), headers: turbo_stream_headers
    end

    assert_response :success
  end

  def test_destroy_requires_authentication
    delete event_votes_path(@event)
    assert_redirected_to sign_in_path
  end

  def test_destroy_publishes_downvote_event_when_user_has_not_voted
    sign_in_user

    assert_difference -> { @event_store.read.stream(@stream_name).of_type(EventDownvoted).to_a.count }, 1 do
      delete event_votes_path(@event), headers: turbo_stream_headers
    end

    assert_response :success
  end

  def test_destroy_does_not_publish_duplicate_downvote_event
    sign_in_user

    # First downvote
    delete event_votes_path(@event), headers: turbo_stream_headers
    assert_response :success

    # Second downvote - should not publish another event
    assert_no_difference -> { @event_store.read.stream(@stream_name).of_type(EventDownvoted).to_a.count } do
      delete event_votes_path(@event), headers: turbo_stream_headers
    end

    assert_response :success
  end

  def test_create_increments_upvote_count
    sign_in_user

    assert_difference -> { @event.reload.vote_count&.upvotes.to_i }, 1 do
      post event_votes_path(@event), headers: turbo_stream_headers
      @event.reload
      @event.vote_count&.reload
    end
  end

  def test_destroy_increments_downvote_count
    sign_in_user

    assert_difference -> { @event.reload.vote_count&.downvotes.to_i }, 1 do
      delete event_votes_path(@event), headers: turbo_stream_headers
      @event.reload
      @event.vote_count&.reload
    end
  end

  private

  def sign_in_user
    user = OpenStruct.new(id: @user_id)
    result = ClerkAuthService::Result.new(true, user, nil, "Signed in successfully")

    fake_service = Minitest::Mock.new
    fake_service.expect :call, result

    ClerkAuthService.stub :new, ->(*) { fake_service } do
      post sign_in_path, params: { email: "test@example.com", password: "password" }
    end

    fake_service.verify
  end

  def turbo_stream_headers
    { "Accept" => "text/vnd.turbo-stream.html" }
  end
end
