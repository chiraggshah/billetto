class CreateEventVoteCounts < ActiveRecord::Migration[7.2]
  def change
    create_table :event_vote_counts do |t|
      t.references :event, null: false, foreign_key: true
      t.integer :upvotes, default: 0, null: false
      t.integer :downvotes, default: 0, null: false

      t.timestamps
    end
  end
end
