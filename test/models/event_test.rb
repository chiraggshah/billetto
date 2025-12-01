# frozen_string_literal: true

require 'test_helper'

class EventTest < ActiveSupport::TestCase

  def setup
    @event = Event.create!(title: 'Music Festival', starts_at: Time.now, billetto_id: '1234')
  end

  def test_should_be_valid_with_valid_attributes
    assert @event.valid?
  end

  def test_should_not_be_valid_without_title
    @event.title = nil
    assert_not @event.valid?
  end

  def test_should_not_be_valid_without_starts_at
    @event.starts_at = nil
    assert_not @event.valid?
  end

  def test_should_not_be_valid_without_billetto_id
    @event.billetto_id = nil
    assert_not @event.valid?
  end

  def test_should_not_have_duplicate_billetto_id
    event = Event.new(title: "Carnival", starts_at: Time.now, billetto_id: @event.billetto_id)
    assert_not event.valid?
  end
end
