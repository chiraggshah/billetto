# frozen_string_literal: true

class UpdateUpvoteCount
  def call(event)
    event_id = event.data[:event_id]

    ApplicationRecord.transaction do
      record = EventVoteCount.lock.find_or_create_by!(event_id: event_id)
      record.upvotes += 1
      record.save!
    end
  end
end
