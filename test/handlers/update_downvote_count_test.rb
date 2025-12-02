# frozen_string_literal: true

require "test_helper"

class UpdateDownvoteCountTest < ActiveSupport::TestCase
  def setup
    @event = Event.create!(title: "Test Event", billetto_id: "test_123", state: :published)
    @handler = UpdateDownvoteCount.new
  end

  def test_call_increments_downvote_count_for_existing_record
    vote_count = EventVoteCount.create!(event: @event, upvotes: 2, downvotes: 5)

    event = EventDownvoted.new(data: { event_id: @event.id, user_id: "user_123" })
    @handler.call(event)

    vote_count.reload
    assert_equal 2, vote_count.upvotes
    assert_equal 6, vote_count.downvotes
  end

  def test_call_creates_vote_count_if_not_exists
    assert_nil @event.vote_count

    event = EventDownvoted.new(data: { event_id: @event.id, user_id: "user_123" })
    @handler.call(event)

    @event.reload
    assert_not_nil @event.vote_count
    assert_equal 0, @event.vote_count.upvotes
    assert_equal 1, @event.vote_count.downvotes
  end

  def test_call_handles_multiple_increments
    vote_count = EventVoteCount.create!(event: @event, upvotes: 0, downvotes: 0)

    event1 = EventDownvoted.new(data: { event_id: @event.id, user_id: "user_123" })
    event2 = EventDownvoted.new(data: { event_id: @event.id, user_id: "user_456" })
    event3 = EventDownvoted.new(data: { event_id: @event.id, user_id: "user_789" })

    @handler.call(event1)
    @handler.call(event2)
    @handler.call(event3)

    vote_count.reload
    assert_equal 0, vote_count.upvotes
    assert_equal 3, vote_count.downvotes
  end
end
