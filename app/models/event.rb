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
  validates :title, presence: true

  has_one :vote_count, class_name: "EventVoteCount", dependent: :destroy

  def upvotes
    vote_count&.upvotes.to_i
  end

  def downvotes
    vote_count&.downvotes.to_i
  end
end
