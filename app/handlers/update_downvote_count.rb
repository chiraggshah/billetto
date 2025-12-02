# frozen_string_literal: true

class UpdateDownvoteCount
  def call(event)
    event_id = event.data[:event_id]

    ApplicationRecord.transaction do
      record = EventVoteCount.lock.find_or_create_by!(event_id: event_id)
      record.downvotes += 1
      record.save!
    end
  end
end
