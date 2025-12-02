# frozen_string_literal: true

class EventsController < ApplicationController
  def index
    @events = Event.includes(:vote_count).order(starts_at: :asc)
  end
end
