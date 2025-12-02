# frozen_string_literal: true

class VotesController < ApplicationController
  before_action :require_authentication
  before_action :set_event

  def create
    unless user_already_voted?(vote_type: EventUpvoted)
      event_store.publish(EventUpvoted.new(data: event_data), stream_name:)
    end

    @event.reload
    @event.vote_count&.reload
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to events_path }
    end
  end

  def destroy
    unless user_already_voted?(vote_type: EventDownvoted)
      event_store.publish(EventDownvoted.new(data: event_data), stream_name:)
    end

    @event.reload
    @event.vote_count&.reload
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to events_path }
    end
  end

  private

  def set_event
    @event ||= Event.includes(:vote_count).find(params[:event_id])
  end

  def stream_name
    "Event$#{@event.id}"
  end

  def event_data
    { event_id: @event.id, user_id: current_user["id"] }
  end

  def event_store
    @event_store ||= Rails.configuration.event_store
  end

  def user_already_voted?(vote_type:)
    events = event_store.read.stream(stream_name).of_type(vote_type).to_a
    events.any? { |e| e.data[:user_id].to_s == current_user["id"].to_s }
  end
end
