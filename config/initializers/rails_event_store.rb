Rails.configuration.to_prepare do
  Rails.configuration.event_store = RailsEventStore::JSONClient.new

  Rails.configuration.event_store.subscribe(UpdateUpvoteCount, to: [ EventUpvoted ])
  Rails.configuration.event_store.subscribe(UpdateDownvoteCount, to: [ EventDownvoted ])
end
