# frozen_string_literal: true

class Event < ApplicationRecord

  enum :state, {
    draft: 'draft',
    completed: 'completed',
    publishing: 'publishing',
    published: 'published',
    deleted: 'deleted',
    cancelled: 'cancelled'
  }, default: :draft

  validates :billetto_id, presence: true, uniqueness: true
  validates :state, presence: true, inclusion: { in: states.keys }
  validates_presence_of :title, :starts_at
end
