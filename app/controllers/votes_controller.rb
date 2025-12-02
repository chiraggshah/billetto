# frozen_string_literal: true

class VotesController < ApplicationController
  before_action :require_authentication
  before_action :set_event

  def create
    @event.votes.find_or_create_by(user: current_user)
  end

  def destroy
    @event.votes.find_by(user: current_user).destroy
  end

  private

  def set_event
    @event ||= Event.find(params[:event_id])
  end
end
